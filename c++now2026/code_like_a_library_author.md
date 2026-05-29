# Code Like a Library Author

*To write the best C++ code, you myst think like a library author*

- it's about treating every component you write as if it were a library
- the user of your library is your future self.
- making you a better engineer.
- The opposite: the "just get it done" mentality:
    - tightly coupled code
    - implementation details leak everywhere
    - hard to test, change
- C++ *is* the language for library authors
    - it gives you the power to build libraries that are:
        - powerful
        - flexible: generatic programming with templates
        - safe: RAII, type system, static assertion
        - efficient: zero cost abstractions
        
## Abstractions
- Namespaces: organize your code and prevent name clasehes
- inline Namespaces are a poewrful tool for versioning your API
- attributes communicate intent to the compiler and other programmers
- assertions
    - static assertions catch contract violations at compile time
    - assert catch library misuse at runtime

## Safety & Resources
- Deterministic destruction: every object will have its dtor called when it goes out of scope in reverse order of creation
- this is so powerful in his opinion as a basis for RAII/safety
### RAII
- the most important C++ idiom.
- he calls is "responsibility" acquisition is initialization. Guarantees cleanup

### Smart Pointers
- automate memory management

### Move semantics & RVO
- Avoid unnecessart copies. Make returning by value cheap and safe.

## Generics and Syntax
- templates: write code that operates on any type
- variadic template: libraries that support arbitrary number/types of arguments
- operator overloading & user defined literals: make custom types feel like built-in types and support specific domains
0 `constexpr`: enable compile time execution.
- perfect forwarding: `Args&&...` 

# The point
- The tools are useless without the right mindset. This is the "how" and "why" behind writing great code.


## Pricinciples
- Think in value semantics, not objecgt identity
- Think in terms of composition instead of inheritance.
    - build complex types from simple independent parts
    - inheritance creates rigid, tightly coupled components
- Think in terms of zero-cost abstractions
    - You don't pay for what you don't use
    - an abtraction should not cost more than the hand-written code it replaces
- Error handling is part of the design
    - don't let it be an afterthought
    - design your api's exception safety guarantees from the start

# The payoff from higher quality code
## Modularity and Testibility
- a compoent with a clean interface is self-contained unit
- can be tested in isolation

## Maintainability and Reusibility
- The Open/Close principle: Software entities should be open for extensio, but closed for modification.
- Customization points allow us to "extend" behavior with breaking any exsiting code.
- A stable interface allows you to rewrite the internals without breaking callers
- A generic component written for one task can often be reused for another

## Composibility
- the ultimate payoff

## Performance
- c++ is for demanding applications
    - small memory footprint, low latency/response times, high throughput, energy efficiency
- the very ideas of using libraries, calling pre-writetn, reusable code, is itself, an abstraction
- but langauge features like inline functions and templates allow us to enjoy this abstraction with little or no overhead.

# Summary
- I will design clean interfaces and hide mu implementations
- I will prefer value types and composition over inheritance
- I will build my code from small, composable, and testable parts

# Takeaways
- The minset matters: tools are secondary
- Think "contract": your public api is a promise
- Compose, don't couple: build with independent, interchangeable parts
- every line of code is library code
