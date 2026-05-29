## Atomics

- operations that can't be observed in a partially complete state
- Very few operations have direct hardware support
- This is where CAS comes into play to make pretty much all operations atomic.
  - x86: CMPXCHG
  - ARMV8.0-A: look with LDREX + STREX or LDXR + STXR (LL/SC)
  - ARMv8.1-A: single instruction - CASE (LSE)
  - Why CAS?
    - You can do any arbitrary expression/operation atomically.
- Sidenote: Seems like non-aligned variables can't be atomic.
  - typically implements it with a spin-lock
  - Because it could theoretically span multiple cache lines which is impossible to be atomic.

## Memory order

- it's easier at the langauge level to prevent compiler reorderings
- cpu re-orderings are harder as they happen by the hardware and the memomry architecture and model there.

### SEQ CST

- behaves as if all operations were executed in sequence.
- acq-rel barrier works if all threads use the same atomic variables.
- seq-cst emits a global extremely powerful instruction that forces all store buffer flushes (he said all in the same core though?)

## Reorder buffer

- facilitates cpu out of order exxecution
- instructions enter the buffer in strict program order
- cpus yank out things they can execute.
- it's a circular queue
- when it makes it's way around the queue, it retires instructions in program order.
- out of order part happens because the functional units of the cpu (apus for example), are allowed to pull in any order that can actually be executed at that time.

## Store Buffer

- the writes are committed to cache dependent on platform
- on x86 they are committed in the order they are written
- on arm, in any order
- in terms of branch prediction, if something was a result of branch prediction and is a speculative state it can't be flushed.
- whenever the cache has spare bandwidth, it's flushed.
- On arm the store buffer can be flushed in any order

## Cache coherency (MESI for example)

- Exclusive means you have the same value as main memory
- The cache line bouncing goes through the nearest common cache.
- To get M state, your copy of the cache line has to request:
  - RFO -> invalidate -> ack
  - Other cache lines have to ack first before you get exclusive access to the cache line
- MOESI only adds a new state "OWNED" where the only correct copy lives in the "OWNED" copy of the cache line
  - There is a cache to cache transfer when another core reads again.
  - Adds significant performance increase.

### Near-Memory Atomics

- Same things, but when you want an atomic increment to be done, but you don't have exclusive access, you just ask the core that does have exclusive access to do the increment for you.

# Lock-free Programming is Dead

## Main points

- Locks work better at high contention
- Locks can work better with atomics
- Lock-free works better at low contention

### Definitions

- Wait-free: every thread always makes progress
- Lock-free: multiple threads attempt, at least on succeeds
- Lock-based: one thread holds the lock, others wait.

## Is lock-free always faster

- On paper it should be since at least one thread always proceeds.
- under hgh contention, spinlock actually seems to outperform atomics (according to his benchmarks)

## The big lie

- wait free referes to execution steps
  - at the high level, algorithmic steps

## Cost of Data Sharing

- exclusive access to cache is what's expensive
- he added a benchmark that tried to show true sharing, false sharing, and no sharing
- Modifying shared data requires cahce locking
- All threads execute modification operation one at a time
  - Best-case is serial execution
  - in reality there is always overhead
- Read-only acess does not require cache locking

## How to Write a Good Spinlock

- When you lock it, make sure you probe it first with read-only access since that doesn't require exclusive access on the internal atomic flag, because that means there's a chance of no cache line ping-pong
  - Write access requires exclusive access to the cacheline.
  - Core that reads the lock transitions to shared state.
  - For exclusive access, recall the RFO are sent to other cores and it waits for ACKs from other cores.
  - Unlock is actually hard because you need to unconditionally write to the flag with exclusive access, but if something else tries to acquire at the same time, both cores are put into the S state, requiring you to RFO again.
    - Aggressive backoff can help with this.
- another part is to yield in the waiting loop

## Lock-free style with locks

- Think about if you were about to write it lock-free, and not actually write it lock-free.
- He gave the example where he updated the max as a shared variable both with a lock and with atomic CAS. He mentioned that of course that the mutex is slower because of all the comparisons were under the lock, while in CAS the comparison happens before the lock free write.
- So if you think like your programming lock free but use locks, it can improve the performance of  mutexes here

At low contention, spin locks seem much worse than atomics.

Why?

- Backend stalls happen for multiple reasons
- Store buffer stalls
- Reorder buffer stalls

Ask fedor for his benchmarking code