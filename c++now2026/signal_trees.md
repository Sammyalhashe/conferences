# Signal Trees as an alternative to queues

## Queues as Schedulers
### Mutex queue
### lock-free queue
### sharded queue (Moody Camel)

- His benchmarks were showing that queue throughput dropped quite quickly as he scaled the number of threads.
- Queues are not bad. It's just that queue based scheduling focuses on readiness.
- They are not really scalable.
- We should look for a system that's fast/fair/scalable

## Signal Trees
- A rediness-selection strucutre
- it doesn't transfer work, nor does it preserve FIFO ordering.
- preservers only the readiness state. Who's ready?
- tree based structure obviously.
### Properties
- selection is lock-free
- wait free signal publication
- Benchmarks show it is must more scalable and fast, while also being almost as fair.
- Child sum property:
    - sum of children equals weight of parent
- perfect binary tree
- leaf nodes represent signals (either on/off - 1/0)
### Setting a signal
- set a leaf to 1:
    - throws off the child-sum property
    - propogate/increment 1 up the tree to restore this property.
    - *set goes from bottom up*
- select
    - starts at the top and moves down the tree
    - internal node counts summarize ready descendants (Child sum prop)
    - zero count nodes:
        - contains no ready descendants and no signals
    - a succeessfual decrement gurantees a traversable path to a ready signal
    - The decrements reserves one ready signal beneth the subtree
    - parent count may temporarily violate child sum property.
#### Selection Bias: Hinting and Fainess
- One hint bit per tree level (just an int - 0 -> left, 1 -> right)
- hints distribute traversal pressure across the tree
- Traversal still skips empty subtrees
- if the bias is not possible, for example right node is zero, then we have to go to the left.
- so it's not a strict rule but just a *hint*
- We need to ajust the hint after each selection
##### Advancing the hint:
- selection follows the current hint when possible
- during traversal, whenever selection goes left while a ready right subtree exists, that right subtree becomes the next candidate region.
- if it chooses left while right is also ready, remember that right subtree
- after selection, advance the hint to the last remembered right subtree
- Clear lower hint bits so traversal starts at the left edge of that subtree.

### Implementation Details
- Nodes are packed counters  forming lanes within `std::atomic<std::uint64_t>` nodes
- Lanes allow for more compact trees with greatly reduced number of levels
- ReducesCAS operations required during `select()`
- Allows selections to consider more than two nodes per CAS operation.
- Leaf level `select()` is wait-free:
    - leaf nodes contain 64 one bit lanes represent 64 indicidual signals
- Tree depth is compile time configurable.
    - they are defined by number of levels, determining their total capacity as well as the fixed number of CAS operations required to complete a `select()` call.
    - Multiple signal trees can be combined to act as one larger scheduler.
    - tradeoff: faster throughput with identical fairness but less ability to select via prioritization.
    - single level signal trees decay to bitsets with comparable fairness under the same selection policy
        - sharded single-level signal trees yeild greatest throughput while retaining near FIFO fairness


## Execution Layer: Signal tree are not executors
- They schedule readiness. Execution layers decide how work executes.
- Each leaf is connected to an execution context
- The producer is responsible for setting the signal that's associated with the execution context.
- The executor thread will continuously go to the root of the tree and try to decrement on its way down to a signal that's attached to the execution context and execute.

1. Producer updates execution context
2. Execution ?Context signals readiness through its associated signal.
3. Worker selects ready context from Signal Tree - clearing signal
4. Worker executes context (he mentioned that I think another bit is set on the execution context that it's executing so that if another worker comes along for this signal, it won't do anything - I think),

Questions:
- what are lanes? Are those the number of signals at each level?
