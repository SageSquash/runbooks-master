local panel = import 'grafana/time-series/panel.libsonnet';

local jobRequestsOnWorkhorse =
  panel.timeSeries(
    '`jobs/request` requests',
    format='ops',
    legendFormat='requests',
    query=|||
      sum(
        job:gitlab_workhorse_http_request_duration_seconds_count:rate1m{environment=~"$environment",stage=~"$stage",route=~".*/api/v4/jobs/request.*"}
      )
    |||,
  );

local runnerRequests(endpoint, statuses='.*') =
  panel.timeSeries(
    'Runner requests for %(endpoint)s [%(statuses)s]' % {
      endpoint: endpoint,
      statuses: statuses,
    },
    format='ops',
    legendFormat='{{status}}',
    drawStyle='bars',
    query=|||
      sum by(status) (
        increase(
          gitlab_runner_api_request_statuses_total{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}",endpoint="%(endpoint)s",status=~"%(statuses)s"}[$__rate_interval]
        )
      )
    ||| % {
      endpoint: endpoint,
      statuses: statuses,
    },
  );

{
  jobRequestsOnWorkhorse:: jobRequestsOnWorkhorse,
  runnerRequests:: runnerRequests,
}
