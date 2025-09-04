local metricsCatalog = import 'servicemetrics/metrics-catalog.libsonnet';
local resourceSaturationPoint = (import 'servicemetrics/resource_saturation_point.libsonnet').resourceSaturationPoint;

{
  fluentd_bufffer: resourceSaturationPoint({
    title: 'Fluentd buffer utilization',
    severity: 's4',
    horizontallyScalable: true,

    // the metrics used here are attributed to a `gcs` service, which is not appropriate for this
    // so overriding with static labels
    staticLabels: {
      type: 'logging',
      tier: 'inf',
      stage: 'main',
    },

    appliesTo: ['logging'],

    description: |||
      Fluentd, specifically `fluentd-archiver` in our infrastructure, reads logs from pubsub as they come in.
      It first stores them in a buffer that is saved to a persistent volume claim, to then upload them to Google Cloud Storage to archive them.

      The buffer size is limited to be smaller than the 2GB persistent volume claim we allocate for the service. When we reach the limit, fluentd will no
      longer pick up logs from pubsub, causing a backlog to grow. This is not user facing.

      When this happens, consider increasing the number of replicas for fluentd [here](https://gitlab.com/gitlab-com/gl-infra/k8s-workloads/tanka-deployments/-/blob/master/environments/fluentd-archiver/values.jsonnet#L36)
    |||,
    grafana_dashboard_uid: 'sat_fluentd_buffer',
    quantileAggregation: 0.99,
    resourceLabels: ['pod'],
    query: |||
      (
        (100 - max_over_time(fluentd_output_status_buffer_available_space_ratio{%(selectorWithoutType)s}[%(rangeInterval)s]))
        / 100
      )
    |||,

    slos: {
      soft: 0.80,
      hard: 0.85,
      alertTriggerDuration: '15m',
    },

    capacityPlanning: {
      strategy: 'quantile99_1h',
    },
  }),
}
