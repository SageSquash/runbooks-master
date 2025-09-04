# ActiveContext

## Purpose

ActiveContext enables AI-powered features that understand your codebase by indexing code files into searchable embeddings. The system chunks code files into logical segments, generates vector embeddings for each chunk, and stores them in a vector database (Elasticsearch, OpenSearch, PostgreSQL with pgvector). This enables Retrieval Augmented Generation (RAG) features like [Codebase as Chat Context](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/codebase_as_chat_context/) in GitLab Duo, where the AI can semantically search your code to provide contextually relevant responses to your questions.

## Quick start

### Concepts

#### ActiveContext Abstraction Layer

The ActiveContext is an abstraction layer over different vector stores used for embeddings indexing, search, and other operations.
See the [Design Document](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/ai_context_abstraction_layer/)
and [How It Works](https://gitlab.com/gitlab-org/gitlab/-/blob/master/gems/gitlab-active-context/doc/how_it_works.md) for an overview.

There are 2 ActiveContext workers:

- [`Ai::ActiveContext::MigrationWorker`](https://gitlab.com/gitlab-org/gitlab/-/blob/master/ee/app/workers/ai/active_context/migration_worker.rb):
runs every 5 minutes and picks up [new migrations](https://gitlab.com/gitlab-org/gitlab/-/blob/master/gems/gitlab-active-context/doc/migrations.md)
- [`Ai::ActiveContext::BulkProcessWorker`](https://gitlab.com/gitlab-org/gitlab/-/blob/master/ee/app/workers/ai/active_context/bulk_process_worker.rb):
runs every minute and processes documents queued for embeddings generation

#### Code Embeddings Pipeline

The Code Embeddings Pipeline is an embeddings indexing pipeline for project code files that makes use of the ActiveContext abstraction layer.
See the [Design Document](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/codebase_as_chat_context/code_embeddings/) for an architecture overview.

The workers in the Code Embeddings Pipeline are scheduled through the [`Ai::ActiveContext::Code::SchedulingWorker`](https://gitlab.com/gitlab-org/gitlab/-/blob/master/ee/app/workers/ai/active_context/code/scheduling_worker.rb). The `SchedulingWorker` runs every minute and checks which workers defined in the [`Ai::ActiveContext::Code::SchedulingService`](https://gitlab.com/gitlab-org/gitlab/-/blob/master/ee/app/services/ai/active_context/code/scheduling_service.rb) are due to run. For further details, please refer to the [Index State Management section in the Design Document](https://handbook.gitlab.com/handbook/engineering/architecture/design-documents/codebase_as_chat_context/code_embeddings/#index-state-management).

#### AI Gateway Embeddings Generation Requests

ActiveContext pipelines send embeddings generation requests to the AI Gateway.

The Code Embeddings Pipeline uses Vertex AI's `text-embedding-005` model and sends embeddings generation requests through the AI Gateway Vertex AI proxy endpoint: `/v1/proxy/vertex-ai/`.

### Related resources

- [Advanced Search runbook](../elastic/advanced-search-in-gitlab.md)

## How-to guides

### Start ActiveContext indexing

To start running the ActiveContext indexing pipelines, you need to [create an `Ai::ActiveContext::Connection` record](https://gitlab.com/gitlab-org/gitlab/-/blob/master/gems/gitlab-active-context/doc/getting_started.md#create-a-connection) then [activate it](https://gitlab.com/gitlab-org/gitlab/-/blob/master/gems/gitlab-active-context/doc/getting_started.md#activate-a-connection). This ensures that the pipeline workers (for example, the ones defined in [`Ai::ActiveContext::Code::SchedulingService`](https://gitlab.com/gitlab-org/gitlab/-/blob/master/ee/app/services/ai/active_context/code/scheduling_service.rb#L6)) will proceed to run.

### Pause the `Ai::ActiveContext::MigrationWorker`

To pause the `MigrationWorker`, you can use [Sidekiq Chatops command to drop jobs]:

```
/chatops run feature set drop_sidekiq_jobs_Ai::ActiveContext::MigrationWorker true --ignore-feature-flag-consistency-check
```

To un-pause/restart, simply delete the drop-job Feature Flag:

```
/chatops run feature delete drop_sidekiq_jobs_Ai::ActiveContext::MigrationWorker --ignore-feature-flag-consistency-check
```

### Pause Indexing

This pauses workers that have operations that access the vector store, ensuring that we avoid data loss during maintenance tasks in the vector store (like upgrades).

**When ActiveContext is using Advanced Search settings**

Pause indexing is controlled by `::Gitlab::CurrentSettings.elasticsearch_pause_indexing` when the ActiveContext connection is for Elasticsearch and it's using the Advanced Search settings ([see reference](https://gitlab.com/gitlab-org/gitlab/-/blob/master/gems/gitlab-active-context/doc/getting_started.md#use-elasticsearch-settings-from-advanced-search)), ie:

```ruby
conn = Ai::ActiveContext::Connection.active

conn.name
=> "elastic"

conn.options
=> { use_advanced_search_config: true }
```

In this scenario, ActiveContext's pause indexing will be affected by any [maintenance or upgrades done for Advanced Search](../elastic/README.md#upgrade-checklist).

**When ActiveContext connection is using its own settings**

TBA

### Toggle ActiveContext indexing

You can toggle ActiveContext indexing by deactivating or activating the relevant `Ai::ActiveContext::Connection`.

**To deactivate the active connection**

This stops all ActiveContext-related workers.

⚠️ _WARNING: This is a destructive action that will require a full reindex and should be used as a last resort. [Pause indexing](#pause-indexing) is the preferred method to use during incidents or maintenance._

```ruby
Ai::ActiveContext::Connection.active.deactivate!
```

**To reactivate a connection**

⚠️ _WARNING: if there is already an existing active connection, this will deactivate that other connection._

```ruby
conn = Ai::ActiveContext::Connection.find_by(name: 'elastic')
conn.activate!
```

## Monitoring

### ActiveContext pipelines

**Log: Code Embeddings Pipeline Workers**

On Kibana, search with `source=pubsub-sidekiq-inf-gprd*` and filter on `json.class=Ai::ActiveContext::Code::SchedulingWorker OR json.meta.caller_id=Ai::ActiveContext::Code::SchedulingWorker`.

This will allow you to trace the Code Embeddings Pipeline workers. You can further filter on the relevant [`Ai::ActiveContext::Code::*` workers defined in the `Ai::ActiveContext::Code::SchedulingService`](https://gitlab.com/gitlab-org/gitlab/-/blob/master/ee/app/services/ai/active_context/code/scheduling_service.rb#L6) to trace the _end-to-end indexing process_.

**Log: Code Embeddings Code Indexing**

On Kibana, search with `source=pubsub-sidekiq-inf-gprd*` and filter on `json.class=Ai::ActiveContext::Code::Indexer OR json.class=Ai::ActiveContext::Code::InitialIndexingService`.

This will allow you to trace the _code indexing_ process.

**Log: ActiveContext Embeddings Generation**

On Kibana, search with `source=pubsub-sidekiq-inf-gprd*` and filter on `json.class=Ai::ActiveContext::BulkProcessWorker OR json.meta.caller_id=Ai::ActiveContext::BulkProcessWorker`.

This will allow you to trace the _embeddings generation process_.

### AI Gateway

**Log: embeddings generations with `text-embedding-005`**

On Kibana, search with `source=pubsub-mlops-inf-gprd*` and filter on `*text-embedding-005*`.

**Dashboard: Vertex AI GCP Quota**

On Grafana, check the [AI Gateway GCP Quota Limits](https://dashboards.gitlab.net/d/ai-gateway-main/ai-gateway-overview?orgId=1&viewPanel=1515902021).
