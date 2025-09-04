{
  mappings: {
    properties: {
      '@timestamp': {
        type: 'date',
      },
      host: {
        properties: {
          name: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
        },
      },
      json: {
        properties: {
          addr: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          'app-namespace': {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          'app-qualified-name': {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          app_status_update_ms: {
            type: 'long',
          },
          application: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          applicationset: {
            properties: {
              Name: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              Namespace: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
            },
          },
          args: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          auto_sync_ms: {
            type: 'long',
          },
          beat: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          build_options_ms: {
            type: 'long',
          },
          caller: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          chart: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          compare_app_state_ms: {
            type: 'long',
          },
          'comparison-level': {
            type: 'long',
          },
          comparison_with_nothing_ms: {
            type: 'long',
          },
          dedup_ms: {
            type: 'long',
          },
          'dest-name': {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          'dest-namespace': {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          'dest-server': {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          diff_ms: {
            type: 'long',
          },
          dir: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          environment: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          'error': {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          eventType: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          execID: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          generator: {
            properties: {
              matrix: {
                properties: {
                  generators: {
                    properties: {
                      clusters: {
                        properties: {
                          selector: {
                            properties: {
                              matchLabels: {
                                properties: {
                                  argocd: {
                                    properties: {
                                      argoproj: {
                                        properties: {
                                          'io/secret-type': {
                                            type: 'text',
                                            fields: {
                                              keyword: {
                                                type: 'keyword',
                                                ignore_above: 256,
                                              },
                                            },
                                          },
                                        },
                                      },
                                    },
                                  },
                                  gitlab: {
                                    properties: {
                                      'com/k8s-cluster-name': {
                                        type: 'text',
                                        fields: {
                                          keyword: {
                                            type: 'keyword',
                                            ignore_above: 256,
                                          },
                                        },
                                      },
                                    },
                                  },
                                },
                              },
                            },
                          },
                          template: {
                            properties: {
                              metadata: {
                                type: 'object',
                              },
                              spec: {
                                properties: {
                                  destination: {
                                    type: 'object',
                                  },
                                  project: {
                                    type: 'text',
                                    fields: {
                                      keyword: {
                                        type: 'keyword',
                                        ignore_above: 256,
                                      },
                                    },
                                  },
                                },
                              },
                            },
                          },
                        },
                      },
                      git: {
                        properties: {
                          files: {
                            properties: {
                              path: {
                                type: 'text',
                                fields: {
                                  keyword: {
                                    type: 'keyword',
                                    ignore_above: 256,
                                  },
                                },
                              },
                            },
                          },
                          repoURL: {
                            type: 'text',
                            fields: {
                              keyword: {
                                type: 'keyword',
                                ignore_above: 256,
                              },
                            },
                          },
                          revision: {
                            type: 'text',
                            fields: {
                              keyword: {
                                type: 'keyword',
                                ignore_above: 256,
                              },
                            },
                          },
                          template: {
                            properties: {
                              metadata: {
                                type: 'object',
                              },
                              spec: {
                                properties: {
                                  destination: {
                                    type: 'object',
                                  },
                                  project: {
                                    type: 'text',
                                    fields: {
                                      keyword: {
                                        type: 'keyword',
                                        ignore_above: 256,
                                      },
                                    },
                                  },
                                },
                              },
                            },
                          },
                          values: {
                            properties: {
                              clusterName: {
                                type: 'text',
                                fields: {
                                  keyword: {
                                    type: 'keyword',
                                    ignore_above: 256,
                                  },
                                },
                              },
                            },
                          },
                        },
                      },
                    },
                  },
                  template: {
                    properties: {
                      metadata: {
                        type: 'object',
                      },
                      spec: {
                        properties: {
                          destination: {
                            type: 'object',
                          },
                          project: {
                            type: 'text',
                            fields: {
                              keyword: {
                                type: 'keyword',
                                ignore_above: 256,
                              },
                            },
                          },
                        },
                      },
                    },
                  },
                },
              },
              selector: {
                properties: {
                  matchLabels: {
                    properties: {
                      observability_slack_bot: {
                        properties: {
                          enabled: {
                            type: 'text',
                            fields: {
                              keyword: {
                                type: 'keyword',
                                ignore_above: 256,
                              },
                            },
                          },
                        },
                      },
                    },
                  },
                },
              },
            },
          },
          git_ms: {
            type: 'long',
          },
          groupKind: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          grpc: {
            properties: {
              code: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              component: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              'error': {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              method: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              method_type: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              request: {
                properties: {
                  claims: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  content: {
                    properties: {
                      appNamespace: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      resourceVersion: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      selector: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                    },
                  },
                },
              },
              service: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
              start_time: {
                type: 'date',
              },
              time_ms: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
            },
          },
          gvks: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          health_ms: {
            type: 'long',
          },
          hostname: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          level: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          live_ms: {
            type: 'long',
          },
          logger: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          logtag: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          manifests_ms: {
            type: 'long',
          },
          message: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          msg: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          name: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          next_rotation: {
            type: 'date',
          },
          normalize_application_ms: {
            type: 'long',
          },
          operation_name: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          patch_ms: {
            type: 'long',
          },
          peer: {
            properties: {
              address: {
                type: 'text',
                fields: {
                  keyword: {
                    type: 'keyword',
                    ignore_above: 256,
                  },
                },
              },
            },
          },
          persist_app_status_ms: {
            type: 'long',
          },
          plugins_ms: {
            type: 'long',
          },
          process_finalizers_ms: {
            type: 'long',
          },
          project: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          protocol: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          reason: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          refresh_app_conditions_ms: {
            type: 'long',
          },
          repo: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          repo_ms: {
            type: 'long',
          },
          requeueAfter: {
            type: 'long',
          },
          resource: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          seconds: {
            type: 'float',
          },
          server: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          set_app_managed_resources_ms: {
            type: 'long',
          },
          setop_ms: {
            type: 'long',
          },
          settings_ms: {
            type: 'long',
          },
          shard: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          stage: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          sync_ms: {
            type: 'long',
          },
          system_info: {
            properties: {
              beat: {
                properties: {
                  path: {
                    properties: {
                      config: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      data: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      home: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      logs: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                    },
                  },
                  type: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  uuid: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                },
              },
              build: {
                properties: {
                  commit: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  libbeat: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  time: {
                    type: 'date',
                  },
                  version: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                },
              },
              go: {
                properties: {
                  arch: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  max_procs: {
                    type: 'long',
                  },
                  os: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  version: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                },
              },
              host: {
                properties: {
                  architecture: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  boot_time: {
                    type: 'date',
                  },
                  containerized: {
                    type: 'boolean',
                  },
                  ip: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  kernel_version: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  mac: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  name: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  os: {
                    properties: {
                      codename: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      family: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      major: {
                        type: 'long',
                      },
                      minor: {
                        type: 'long',
                      },
                      name: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      patch: {
                        type: 'long',
                      },
                      platform: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      version: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                    },
                  },
                  timezone: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  timezone_offset_sec: {
                    type: 'long',
                  },
                },
              },
              process: {
                properties: {
                  capabilities: {
                    properties: {
                      bounding: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      effective: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      permitted: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                    },
                  },
                  cwd: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  exe: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  name: {
                    type: 'text',
                    fields: {
                      keyword: {
                        type: 'keyword',
                        ignore_above: 256,
                      },
                    },
                  },
                  pid: {
                    type: 'long',
                  },
                  ppid: {
                    type: 'long',
                  },
                  seccomp: {
                    properties: {
                      mode: {
                        type: 'text',
                        fields: {
                          keyword: {
                            type: 'keyword',
                            ignore_above: 256,
                          },
                        },
                      },
                      no_new_privs: {
                        type: 'boolean',
                      },
                    },
                  },
                  start_time: {
                    type: 'date',
                  },
                },
              },
            },
          },
          tag: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          tier: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          time: {
            type: 'date',
          },
          time_ms: {
            type: 'long',
          },
          timestamp: {
            type: 'date',
          },
          type: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          uuid: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          version: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
        },
      },
      kubernetes: {
        properties: {
          container_image: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          container_name: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          host: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          namespace_name: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          pod_ip: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          pod_name: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          region: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
          zone: {
            type: 'text',
            fields: {
              keyword: {
                type: 'keyword',
                ignore_above: 256,
              },
            },
          },
        },
      },
      publish_time: {
        type: 'date',
      },
      type: {
        type: 'text',
        fields: {
          keyword: {
            type: 'keyword',
            ignore_above: 256,
          },
        },
      },
    },
  },
}
