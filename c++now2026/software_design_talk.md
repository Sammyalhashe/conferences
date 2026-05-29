# Lasting Quality

## Types of Qualities
### Process Quality
- meeting delivery dates
- meetin gbudgets
- reliable, repeatable development

### Structural quality
- testability
- malleability
- understandability
- efficiency
- securirity

### Functional quality
- meeting specified requirements
- low defect coutns
- good enough performance

### What matters?
- He makes the point that people tend to focus on/get excited about  Process and Functional quality, but he argues that structural quality is more important.
    - he argues that focusing on functional quality leads to the other two.
    - People get excited about the other two because they are more measurable (graphs/charts and stuff)
    - So if we're able to improve the measurability of the structural stuff, we can only benefit.

#### Understandability
- Extensible
- Easy to read the code and maintain

#### Efficiency
- "efforts are not wasted"

### What this talk is mainly about?
- Composability and Abstraction
- Look up the talk [Simple made easy]
    - He really recommends this talk
- We want to design something where "N" is correct, but maybe right now we're currently designing for 1 or 2. And I assume the numbers here are features.
- "Encouraage to understand why something is being done"
    - Code is nothing a low-fidelity representation of what our idea is.
    - Context matters a lot when talking about why we are doing something.

- Random sidenote: `// clang-format on/off` lets you turn on off `clang-format` in certain parts of the code.

## How do we test that?
-  [Types vs tests]
- TDD in his head is "Type Driven Development"
- Types are the thing that determine correctness.
- Obviously not guaranteed, but this is the system you should strive for.

## Pragmatism
- You can be an idealist in your design/architecture of what you're building.

*Lasting quality comes from structural quality - they are the same thing*

- Think deeply
- ruthless decomposition
- composition
- Communicate intent through abstraction
    - abstraction is good and doesn't have to cost anything at runtime
- Application of libraries
    - think of programs as a colelction of libraries

[Simple made easy]: https://www.youtube.com/watch?v=SxdOUGdseq4
[Types vs tests]: 
