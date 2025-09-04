local panels = import './panels.libsonnet';
local panel = import 'grafana/time-series/panel.libsonnet';

local durationHistogram() = panels.heatmap(
  'Pending job queue duration histogram',
  |||
    sum by (le) (
      increase(gitlab_runner_job_queue_duration_seconds_bucket{environment=~"$environment", stage=~"$stage", project_jobs_running=~"$project_jobs_running", shard=~"${shard:pipe}"}[$__rate_interval])
    )
  |||,
  color_mode='spectrum',
  color_colorScheme='Oranges',
  legend_show=true,
  intervalFactor=1,
);

local pendingSize() =
  panel.timeSeries(
    title='Pending jobs queue size',
    legendFormat='{{runner_type}}',
    format='short',
    linewidth=2,
    query=|||
      max by(shard) (
        gitlab_runner_job_queue_size{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}
      )
    |||,
  );

local acceptableQueuingDurationExceeded() =
  panel.timeSeries(
    title='Acceptable job queuing duration exceeded',
    legendFormat='{{shard}}',
    format='short',
    linewidth=2,
    query=|||
      sum by (shard) (
        increase(
          gitlab_runner_acceptable_job_queuing_duration_exceeded_total{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}[$__rate_interval]
        )
      )
    |||,
  );

local queuingFailureRate() =
  panel.timeSeries(
    title='Jobs queuing failure rate',
    legendFormat='{{shard}}',
    format='percentunit',
    linewidth=2,
    query=|||
      sum by (shard) (
        rate(
          gitlab_runner_acceptable_job_queuing_duration_exceeded_total{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}[$__rate_interval]
        )
      )
      /
      sum by (shard) (
        rate(
          gitlab_runner_jobs_total{environment=~"$environment", stage=~"$stage", shard=~"${shard:pipe}"}[$__rate_interval]
        )
      )
    |||,
  );

{
  durationHistogram:: durationHistogram,
  pendingSize:: pendingSize,
  acceptableQueuingDurationExceeded:: acceptableQueuingDurationExceeded,
  queuingFailureRate:: queuingFailureRate,
}
