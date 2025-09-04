local runwayArchetype = import 'service-archetypes/runway-archetype.libsonnet';
local metricsCatalog = import 'servicemetrics/metrics.libsonnet';
local rateMetric = metricsCatalog.rateMetric;
local customRateQuery = metricsCatalog.customRateQuery;
local runwayHelper = import 'service-archetypes/helpers/runway.libsonnet';

local baseSelector = { type: 'duo-workflow-svc' };

metricsCatalog.serviceDefinition(
  runwayArchetype(
    type='duo-workflow-svc',
    team='agent_foundations',
    severity='s4',
    featureCategory='agent_foundations',
    apdexScore=0.95,
    errorRatio=0.95,
    externalLoadBalancer=true,
  )
  {
    local runwayLabels = runwayHelper.labels(self),
    local grpcLabels = [
      'grpc_code',
      'grpc_method',
      'grpc_service',
      'grpc_type',
    ],
    local llmLabels = [
      'model',
      'request_type',
      'stop_reason',
    ],

    serviceLevelIndicators+: {
      server: {
        severity: 's4',
        userImpacting: true,
        featureCategory: 'agent_foundations',
        useConfidenceLevelForSLIAlerts: '98%',
        description: |||
          This SLI monitors all Duo Workflow Service GRPC requests.
          GRPC failures which are considered to be the "server's fault" are counted as errors.
        |||,

        monitoringThresholds: {
          apdexScore: 0.95,
          errorRatio: 0.95,
        },

        requestRate: rateMetric(
          counter='grpc_server_handled_total',
          selector=baseSelector
        ),

        errorRate: rateMetric(
          counter='grpc_server_handled_total',
          selector=baseSelector {
            grpc_code: { noneOf: ['OK'] },
          }
        ),

        significantLabels: grpcLabels + runwayLabels,
      },

      tool_use: {
        severity: 's4',
        userImpacting: true,
        featureCategory: 'agent_foundations',
        useConfidenceLevelForSLIAlerts: '98%',
        description: |||
          This SLI monitors tool failure rates within agent platform sessions. Tool failures are
          non-fatal events that don't immediately terminate sessions since agents can retry or use
          alternative approaches, but increasing failure rates serve as early warning indicators of
          potential system issues.
        |||,
        monitoringThresholds: {
          errorRatio: 0.99,
        },

        requestRate: rateMetric(
          counter='duo_workflow_tool_call_seconds_count',
          selector=baseSelector
        ),

        errorRate: rateMetric(
          counter='agent_platform_tool_failure_total',
          selector=baseSelector
        ),

        significantLabels: ['tool_name', 'flow_type'] + runwayLabels,
      },

      llm: {
        severity: 's4',
        userImpacting: true,
        featureCategory: 'agent_foundations',
        useConfidenceLevelForSLIAlerts: '98%',
        description: |||
          This SLI monitors all Duo Workflow LLM requests.
          Failure indicates that a root cause analysis for unknown stop reason is required.
        |||,
        monitoringThresholds: {
          errorRatio: 0.99,
        },

        requestRate: rateMetric(
          counter='duo_workflow_llm_response_total',
          selector=baseSelector
        ),

        errorRate: rateMetric(
          counter='duo_workflow_llm_response_total',
          selector=baseSelector {
            stop_reason: { noneOf: ['end_turn', 'stop_sequence', 'tool_use'] },
          }
        ),

        significantLabels: llmLabels + runwayLabels,
      },

      checkpoint_errors: {
        severity: 's4',
        userImpacting: true,
        featureCategory: 'agent_foundations',
        useConfidenceLevelForSLIAlerts: '98%',
        description: |||
          This SLI monitors checkpoint errors in Duo Workflow Service.
          Tracks checkpoint operation failures that could impact workflow persistence.
        |||,

        monitoringThresholds: {
          errorRatio: 0.95,
        },

        requestRate: rateMetric(
          counter='duo_workflow_checkpoint_total',
          selector=baseSelector
        ),

        errorRate: rateMetric(
          counter='duo_workflow_checkpoint_total',
          // Catch both 4xx and 5xx errors
          selector=baseSelector {
            status_code: { re: '[45]..' },
          }
        ),

        significantLabels: ['status_code'] + runwayLabels,
      },

      model_completion: {
        severity: 's4',
        userImpacting: true,
        featureCategory: 'agent_foundations',
        useConfidenceLevelForSLIAlerts: '98%',
        description: |||
          This SLI monitors model completion success rate in Duo Workflow Service.
          Tracks the ratio of successful model completions to total completion attempts.
        |||,

        monitoringThresholds: {
          errorRatio: 0.95,
        },
        // A combination of llm_response (for successful responses) and model_completion_errors
        // (for unsuccessful requests)
        requestRate: customRateQuery(|||
          sum(rate(duo_workflow_llm_response_total{type="duo-workflow-svc"}[%(burnRate)s])) +
          sum(rate(duo_workflow_model_completion_errors_total{type="duo-workflow-svc"}[%(burnRate)s]))
        |||),

        errorRate: customRateQuery(|||
          sum(rate(duo_workflow_model_completion_errors_total{type="duo-workflow-svc"}[%(burnRate)s]))
        |||),

        significantLabels: ['model', 'provider', 'http_status', 'error_type'] + llmLabels + runwayLabels,
      },
    },
  },
)
