// See modular_coyote/code/preference_stuff/dm_profiler.dm
// Uncomment to compile the profiler in. When it's not defined, every DM_PROFILE_* macro
// resolves to the bare code (or nothing), so there is zero runtime overhead.
// #define DM_PROFILER_ENABLED

#ifdef DM_PROFILER_ENABLED
#define DM_PROFILE_START(label) dm_profiler_start(label)
#define DM_PROFILE_STOP(label) dm_profiler_stop(label)
/// Times a single expression and returns its value
#define DM_PROFILE_CALL(label, call) dm_profiler_stop_return(label, (dm_profiler_start(label) || (call)))
#else
#define DM_PROFILE_START(label)
#define DM_PROFILE_STOP(label)
#define DM_PROFILE_CALL(label, call) (call)
#endif
