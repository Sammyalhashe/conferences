# When Abstractions Fix Too Much
*Towards Flexible Library Design*
*Patrick Roberts*

performance can be a correctness issue, and this can depend on the library imp. If the lib imp is too strict, the only replacement is reimplementation.

## A Core Tension of Abstractions
|> *"Abstraction is the elimination of the irrelevant and the amplification of the essential"*


## Policies for Mechanisms
Policy-based design

### Capability
- unary/binary capabilities for example
- the intention is to type-erase the objects as the receiver of the operations.
### Dispatch
- look up dispatch/static dispatch
