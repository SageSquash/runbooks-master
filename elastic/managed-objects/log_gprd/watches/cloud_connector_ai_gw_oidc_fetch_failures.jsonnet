local schedule_mins = 5;  // Run this watch at this frequency, in minutes
local query_period = schedule_mins + 1;  // Allow for some overlap in case there is a delay with scheduling the query; redundancy is OK
local alert_threshold = 0;

// We currently match exact log error messages which are oddly specific. This approach has several downsides and therefore temporary.
// We aim to improve that under https://gitlab.com/gitlab-org/cloud-connector/gitlab-cloud-connector/-/issues/92
local es_query = {
  search_type: 'query_then_fetch',
  indices: [
    'pubsub-mlops-inf-gprd-*',
  ],
  rest_total_hits_as_int: true,
  body: {
    query: {
      bool: {
        filter: [
          {
            range: {
              '@timestamp': { gte: std.format('now-%dm', query_period), lte: 'now' },
            },
          },
          {
            term: {
              'json.jsonPayload.logger.keyword': 'cloud_connector',
            },
          },
          {
            bool: {
              should: [
                {
                  term: {
                    'json.jsonPayload.message.keyword': 'Old JWKS re-cached: some key providers failed',
                  },
                },
                {
                  term: {
                    'json.jsonPayload.message.keyword': 'Incomplete JWKS cached: some key providers failed, no old cache to fall back to',
                  },
                },
              ],
              minimum_should_match: 1,
            },
          },
        ],
      },
    },
  },
};

{
  trigger: {
    schedule: {
      interval: std.format('%dm', schedule_mins),
    },
  },
  input: {
    search: {
      request: es_query,
    },
  },
  condition: {
    compare: {
      'ctx.payload.hits.total': {
        gt: alert_threshold,
      },
    },
  },
  actions: {
    'notify-slack': {
      slack: {
        message: {
          from: 'ElasticCloud Watcher: AI GW OIDC fetch failure!',
          to: [
            '#g_scss_authentication_alerts',
          ],
          text: |||
            AI Gateway: JWKS sync failed!
            :kibana: <https://log.gprd.gitlab.net/app/r/s/E0LWO|Errors over last 24 hours>
            For troubleshooting refer to <https://gitlab.com/gitlab-com/runbooks/-/blob/master/docs/cloud_connector/alerts/AiGatewayJwksFetchFailed.md|the runbook>
          |||,
        },
      },
    },
  },
}
