# Taskflow
- header only lib
- define complex scheduling graphs for concurrent implications
- Uses something called a Chase-Lev deque
    - single producer multi consumer
    - two sides to the queue
        - push/pop from the bottom: no contention
        - setaling from the top: low contention
    - Each worker has its own bounded Chase-Lev deque.
        - If it finishes all its tasks scheduled on its deque, it can go try stealing work from other worker's Chase-Lev deque.
    - There is a global unbounded Chase-Lev deque also for things to steal from.
    - They order the queue tasks greedily from the most time-consuming taks or effort task to the least. Theory backs up that this is more efficient.

