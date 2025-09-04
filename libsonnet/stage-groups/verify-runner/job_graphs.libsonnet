local helpers = import './helpers.libsonnet';
local panels = import './panels.libsonnet';
local basic = import 'grafana/basic.libsonnet';
local panel = import 'grafana/time-series/panel.libsonnet';

local runningJobsGraph(aggregators=[]) =
  helpers.aggregationTimeSeries(
    'Jobs running on GitLab Inc. runners (by %s)',
    |||
      sum by(%s) (
        gitlab_runner_jobs{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}
      )
    |||,
    aggregators,
  );

local runnerJobFailuresGraph(aggregators=[]) =
  helpers.aggregationTimeSeries(
    'Failures on GitLab Inc. runners (by %s)',
    |||
      sum by (%s)
      (
        increase(gitlab_runner_failed_jobs_total{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}",failure_reason=~"$runner_job_failure_reason"}[$__rate_interval])
      )
    |||,
    aggregators,
  );

local startedJobsGraph(aggregators=[], stack=true) =
  helpers.aggregationTimeSeries(
    'Jobs started on runners (by %s)',
    |||
      sum by(%s) (
        increase(gitlab_runner_jobs_total{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}[$__rate_interval])
      )
    |||,
    aggregators,
    stack=stack,
  );

local startedJobsQuery(interval='$__rate_interval') =
  |||
    sum by(shard) (
      increase(
        gitlab_runner_jobs_total{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}[%(interval)s]
      )
    )
  ||| % { interval: interval };

local startedJobsPieChart() =
  panels.pieChart(
    'Started jobs',
    query=startedJobsQuery(interval='$__range'),
    legendFormat='{{shard}}',
    instant=true,
  );

local startedJobsCounter() =
  basic.statPanel(
    title=null,
    panelTitle='Started jobs',
    color='green',
    query=startedJobsQuery(),
    legendFormat='{{shard}}',
    unit='short',
    decimals=1,
    colorMode='value',
    instant=false,
    interval='1d',
    intervalFactor=1,
    reducerFunction='sum',
    justifyMode='center',
  );

local finishedJobsDurationHistogram() =
  panels.heatmap(
    'Finished job durations histogram',
    |||
      sum by (le) (
        rate(gitlab_runner_job_duration_seconds_bucket{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}[$__rate_interval])
      )
    |||,
    color_mode='spectrum',
    color_colorScheme='Blues',
    legend_show=true,
    intervalFactor=1,
  );

local finishedJobsMinutesIncreaseGraph() =
  panel.timeSeries(
    title='Finished job minutes increase',
    legendFormat='{{shard}}',
    format='short',
    interval='',
    intervalFactor=5,
    drawStyle='bars',
    stack=true,
    query=|||
      sum by(shard) (
        increase(gitlab_runner_job_duration_seconds_sum{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}[$__rate_interval])
      )/60
    |||,
  ) + {
    targets+: [{
      expr: |||
        avg (
          increase(gitlab_runner_job_duration_seconds_sum{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}[$__rate_interval])
        )/60
      |||,
      format: 'time_series',
      interval: '',
      intervalFactor: 10,
      legendFormat: 'avg',
    }],
    seriesOverrides+: [{
      alias: 'avg',
      drawStyle: 'lines',
      color: '#ff0000ff',
      fill: 0,
      linewidth: 2,
      zindex: 3,
    }],
  };

local finishedJobsMinutesIncreaseQuery(interval='$__rate_interval') =
  |||
    sum by(shard) (
      increase(
        gitlab_runner_job_duration_seconds_sum{environment=~"$environment",stage=~"$stage",shard=~"${shard:pipe}"}[%(interval)s]
      )
    )/60
  ||| % { interval: interval };

local finishedJobsMinutesIncreasePieChart() =
  panels.pieChart(
    'Finished job minutes increase',
    query=finishedJobsMinutesIncreaseQuery(interval='$__range'),
    legendFormat='{{shard}}',
    instant=true,
  );

local finishedJobsMinutesIncreaseCounter() =
  basic.statPanel(
    title=null,
    panelTitle='Finished job minutes increase',
    color='green',
    query=finishedJobsMinutesIncreaseQuery(),
    legendFormat='{{shard}}',
    unit='short',
    decimals=1,
    colorMode='value',
    instant=false,
    interval='1d',
    intervalFactor=1,
    reducerFunction='sum',
    justifyMode='center',
  );

{
  running:: runningJobsGraph,
  failures:: runnerJobFailuresGraph,
  started:: startedJobsGraph,
  finishedJobsMinutesIncrease:: finishedJobsMinutesIncreaseGraph,

  startedCounter:: startedJobsCounter,
  startedPieChart:: startedJobsPieChart,
  finishedJobsMinutesIncreaseCounter:: finishedJobsMinutesIncreaseCounter,
  finishedJobsMinutesIncreasePieChart:: finishedJobsMinutesIncreasePieChart,

  finishedJobsDurationHistogram:: finishedJobsDurationHistogram,
}
