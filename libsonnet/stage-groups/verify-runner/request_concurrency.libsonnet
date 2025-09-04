local g = import 'github.com/grafana/grafonnet/gen/grafonnet-latest/main.libsonnet';
local panel = import 'grafana/time-series/panel.libsonnet';
local ts = g.panel.timeSeries;

local limitsAndInFlight() =
  panel.multiTimeSeries(
    title='Request concurrency',
    format='short',
    linewidth=1,
    queries=[
      {
        query: |||
          sum by (shard) (
            gitlab_runner_request_concurrency_hard_limit{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}
          )
        |||,
        legendFormat: 'hard limit',
      },
      {
        query: |||
          sum by (shard) (
            gitlab_runner_request_concurrency_adaptive_limit{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}
          )
        |||,
        legendFormat: 'adaptive limit',
      },
      {
        query: |||
          sum by (shard) (
            gitlab_runner_request_concurrency_used_limit{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}
          )
        |||,
        legendFormat: 'used limit',
      },
      {
        query: |||
          sum by (shard) (
            gitlab_runner_request_concurrency{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}
          )
        |||,
        legendFormat: 'requests in flight',
      },
    ]
  )
  + ts.standardOptions.withOverridesMixin({
    matcher: {
      id: 'byName',
      options: 'hard limit',
    },
    properties: [
      {
        id: 'custom.lineWidth',
        value: 3,
      },
      {
        id: 'color',
        value: {
          mode: 'fixed',
          fixedColor: 'red',
        },
      },
    ],
  })
  + ts.standardOptions.withOverridesMixin({
    matcher: {
      id: 'byName',
      options: 'adaptive limit',
    },
    properties: [
      {
        id: 'custom.lineWidth',
        value: 2,
      },
      {
        id: 'color',
        value: {
          mode: 'fixed',
          fixedColor: 'orange',
        },
      },
    ],
  })
  + ts.standardOptions.withOverridesMixin({
    matcher: {
      id: 'byName',
      options: 'used limit',
    },
    properties: [
      {
        id: 'custom.lineWidth',
        value: 2,
      },
      {
        id: 'color',
        value: {
          mode: 'fixed',
          fixedColor: 'yellow',
        },
      },
    ],
  })
  + ts.standardOptions.withOverridesMixin({
    matcher: {
      id: 'byName',
      options: 'requests in flight',
    },
    properties: [
      {
        id: 'custom.lineWidth',
        value: 1,
      },
      {
        id: 'color',
        value: {
          mode: 'fixed',
          fixedColor: 'green',
        },
      },
    ],
  })
;

local exceeded() =
  panel.timeSeries(
    title='Request concurrency exceeded',
    legendFormat='exceeded',
    format='short',
    linewidth=2,
    query=|||
      sum by (shard) (
        increase(
          gitlab_runner_request_concurrency_exceeded_total{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}[$__rate_interval]
        )
      )
    |||
  );

{
  limitsAndInFlight:: limitsAndInFlight,
  exceeded:: exceeded,
}
