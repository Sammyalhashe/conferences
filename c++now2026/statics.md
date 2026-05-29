Started with the issues with double checked logcking protocol (DCLP)

Mentions that cpu re-ordering causes DCLP to fail

He fixes DCLP with atomic singleton initialization with sequential consistency semantics.

it's called double check because the mutex is acquired twice in two checks.

he then mntions that he can make it better by using acquire/release instead of sequential consistency


# c++11 magic statics
- in c++11, added concurrent initialization calude.
- guarantee:
    - the compiler must generate code that ensures:
        - exacty once initialization
        - blocking
        - visibility
        - exception retry
- what is a magic static:
    - a function local static is a magic static when its initializer requires dynamic initialization
    - anything evaluated at compile time is not a magic static.
    - if something has a default non-trivial ctor, static initialization can depend on the compiler if it's classified as magic.
- magic static destruction
    - magic static objects with dtors are desttroyed as part of the call to `std::exit`
        - returning from `main` causes this call.
    - destruction of magic setatic objects are called after main exited.
- `atexit` can be used to run code after main

## The algorithms behind the magic
- WG21 Paper: N2660
- part of the propsal was about "intialization of function-local-static-duration objects"
- Mike Burrows Algo:
    - Each function-local static gets a guard variable - a single integer that tracks its init state
    - it uses a single mutex and a single CV shared across all function local statics in a binary.
    - per thread also has a thread local `thread_epoch` variable
    - guard variable state is started at `NOT_YET_INIT`, then one thread will update it to `BEING_INIT`, then set to `global_epoch`
    - `global_epoch` starts with 0 and then advances by 1, everytime an intialization is completed. monontonically increasing.
    - in the fast path, it actually uses a non atomic integer for the guard. The algorithm specifies that it should be an atomic_t, but in x86/arm, aligned integer access satisfies the same properties. It also loads from `thread_epoch` which is a thread-local var which is obviously fine.
    - GCC and MSVC (with modifications) uses this algo.
- clang uses a different algorithm (I think called Itanium)
    - itanium seems to be flexible in regards to its underlying mutex: mutex vs futex for example.
