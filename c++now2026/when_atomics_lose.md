# When Atomics close
*Sampad Acharya*

## Locking mechanism refresher
- it depends on who wins between atomcis and mustex
    - architecture
    - contention
    - ...
- Mutex
    - Uncontended = CAS on a cache line
    - Contended = CAS +  futex sleep
- Atomic
    - instructions try to get access to the cache line in *M* state
    - atomic broadcast is the pipeline stall
        - if another core has a copy of the cache line in *M* state the core has to wait and refetch.
- CAS and *fetch_add*
    - fetch_add is an unconditional atomic increment. Gets exclusive access to the cache line in a single instruction.
    - CAS can fail intermediary and needs to be re-fetched to validate.

- On ARM cache line ping ponging with atomics is much more of an issue since LL/SC requires more retrying, which adds an extra amount of cache invalidations that may be unsuccessful.
- ARM also has a weaker memory model, allowing for more reordering at various levels.
    - This requires the use of more barriers on ARM, adding extra overehead.
