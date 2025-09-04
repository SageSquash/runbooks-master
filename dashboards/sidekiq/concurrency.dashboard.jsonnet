local grafana = import 'github.com/grafana/grafonnet-lib/grafonnet/grafana.libsonnet';
local platformLinks = import 'gitlab-dashboards/platform_links.libsonnet';
local basic = import 'grafana/basic.libsonnet';
local layout = import 'grafana/layout.libsonnet';
local templates = import 'grafana/templates.libsonnet';
local panel = import 'grafana/time-series/panel.libsonnet';
local template = grafana.template;

basic.dashboard(
  'Worker Concurrency Detail',
  tags=['type:sidekiq', 'detail'],
)
.addTemplate(templates.stage)
.addTemplate(template.new(
  'worker',
  '$PROMETHEUS_DS',
  'label_values(sidekiq_concurrency_limit_current_concurrent_jobs{environment="$environment", type="sidekiq"}, worker)',
  current='ProcessCommitWorker',
  refresh='load',
  sort=1,
  multi=true,
  includeAll=true,
  allValues='.*',
))
.addPanels(
  layout.rowGrid(
    'Concurrency limit queue',
    [
      panel.timeSeries(
        stableId='queue-size',
        title='Concurrency limit queue sizes',
        description='Number of jobs queued by the concurrency limit middleware',
        query=|||
          max by (worker) (
            max_over_time(
              sidekiq_concurrency_limit_queue_jobs{environment="$environment", type="sidekiq", stage="$stage", worker=~"$worker"}[$__interval]
            )
          )
        |||,
        interval='1m',
        linewidth=1,

        legend_show=true,
      ),
      panel.timeSeries(
        title='Worker deferment rate',
        description='Rate of of jobs deferred by the concurrency limit middleware into the concurrency limit queue.',
        query=|||
          sum by (worker) (
            rate(
              sidekiq_concurrency_limit_deferred_jobs_total{environment="$environment", type="sidekiq", stage="$stage", worker=~"$worker"}[$__interval]
            )
          )
        |||,
        interval='1m',
        linewidth=1,
        legend_show=true,
      ),
    ],
    startRow=100
  ) + layout.rowGrid(
    'Concurrency limit',
    [
      panel.timeSeries(
        title='Worker concurrency',
        description='Current number of concurrent running jobs.',
        query=|||
          max by (worker) (
            max_over_time(
              sidekiq_concurrency_limit_current_concurrent_jobs{environment="$environment", type="sidekiq", stage="$stage", worker=~"$worker"}[$__interval]
            )
          )
        |||,
        interval='1m',
        linewidth=1,
        legend_show=true,
      ),
      panel.timeSeries(
        title='Max limit',
        description='Max number of concurrent running jobs.',
        query=|||
          max by (worker) (
            max_over_time(
              sidekiq_concurrency_limit_max_concurrent_jobs{environment="$environment", type="sidekiq", stage="$stage", worker=~"$worker"}[$__interval]
            )
          )
        |||,
        interval='1m',
        linewidth=1,
        legend_show=true,
      ),
      panel.timeSeries(
        title='Current limit (subject to throttling)',
        description='Number of concurrent jobs currently allowed to run subject to throttling. Equal to `Max concurrency limit` under normal condition.',
        query=|||
          max by (worker) (
            max_over_time(
              sidekiq_concurrency_limit_current_limit{environment="$environment", type="sidekiq", stage="$stage", worker=~"$worker"}[$__interval]
            )
          )
        |||,
        interval='1m',
        linewidth=1,
        legend_show=true,
      ),
      grafana.text.new(
        title='Details',
        mode='markdown',
        content=|||
          When `Worker concurrency` hits the limit, additional jobs are buffered in a separate Concurrency limit queue.

          All workers `Current limit` initially starts at `Max limit`. The `Current limit` is reduced (throttled) when the worker exceeds its database usage limits.

          Upon throttling, the current limit is gradually recovered towards its `Max limit`.
        |||
      ),
    ],
    startRow=200
  ) + layout.grid(
    [
      panel.timeSeries(
        title='Throttling Events',
        description='Binary indicator showing whether throttling occurred (1) or not (0).',
        query=|||
          clamp(
            sum by (worker, strategy) (
              increase(
                sidekiq_throttling_events_total{environment="$environment", type="sidekiq", stage="$stage", worker=~"$worker"}[$__interval]
              )
            ), 0, 1
          )
        |||,
        interval='1m',
        linewidth=1,
        legend_show=true,
      ),
    ],
    startRow=300
  )
)
.trailer()
+ {
  links+:
    platformLinks.triage +
    platformLinks.services +
    [
      platformLinks.dynamicLinks('Sidekiq Detail', 'type:sidekiq'),
    ],
}
