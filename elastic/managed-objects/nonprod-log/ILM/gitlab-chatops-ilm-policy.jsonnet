{
  policy: {
    phases: {
      hot: {
        min_age: '0ms',
        actions: {
          set_priority: {
            priority: 100,
          },
        },
      },
      warm: {
        min_age: '2d',
        actions: {
          set_priority: {
            priority: 10,
          },
        },
      },
      delete: {
        min_age: '120d',
        actions: {
          delete: {},
        },
      },
    },
  },
}
