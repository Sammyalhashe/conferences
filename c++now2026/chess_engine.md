# Chess Engine Talk

## Learning Ops
- Performance
    - Benchmarking, avoiding branches, tempaltes, consteval/constexpr, and zero-cost abstractions
- Search
    - Alhpha-beta pruning, iterative deepening, and transposition tables.
- Evaluation
    - Translating qualitative chess concepts into numerical values

## Data Structures
### Definitions
- Board: 8 x8 grib of squares
- Rank: rows, labeled 1-8
- File: cols, labelled A-H
- Square: an index (0-63) representing the index on the board
- Bitboard: An unsigned 64 bit integer representing piece presence
    - Just a bit mask
*He learned that putting `[[nodiscard]]` on the class level makes functions that return it also be `[[nodiscard]]`. It's not transitive though.*
- Piece: six different pieces as an enum derived from an unsigned 8 bit integer.
- Side: White/Black side
    - White pieces are capital in textual repr.
- Position: The state of the game at a specific moment:
    - state of the pieces
    - all possible possible moves to make at that specific point
## Move Generation
- ie for knights:
    - get knight attacks
    - get "pseudo attacks": all the spots the knight can potentially jump
    - get "valid positions": all the positions free or occupied by opposing piece (bitwise not the occupuied bitboard of your side's positions)
    - bitwise and the pseudo and valid positions
    - You also have to handle positions that put your king in check
### Sliding pieces
- rooks, bishops, queens
- Algorithm:
    - slides along the ray until a blocker is hut. Include the blocker
    - Filter the last square:
        - if empty, include as quiet move
        - in enemy, include as capture move
        - if friendly, exclude
    - ie for rook:
        - position.getPieces for all occupied squares
        - generate pseudo moves with the algorithm (taking the occupied bitboard)
        - generate friendly pieces and bitwise negate it
        - bitwise and the pseudo moves and friendly pieces for final moves
    - A bishop is the same but with diagonal moves
    - A queen is considered both a queen and a rook and we bitwise or both generated moves together.
## Fast Sliding Piece move generation
- he benchmarked his code and it was too slow.
### Techniques
1) Brute force create a map of all possible moves for a piece (with a double array) and have a lookup table based on piece and occupancy
    - Generating these lookup tables takes up zettabytes of space. Not an option
2) A rook is only affected by pieces on its own rank and file, excluding edges (edges don't matter because if you can make it to the square before the edge, it's either the edge is blocked or not and you filter it out later.)
    - So we use the same idea as before, but with an array indexed by square, with elements being a map of bitboard to bitboard.
3) PEXT
    - Approach 2 used maps because occupancy bitboards don't form contiguous indices
    - What if we could force them to be contiguous.
    - Parallel bits extract (PEXT) instruction
        - use a mask to only make sure we care about the bits that are 1.
        - Smushes all bits that are set to 1 all the way to the right.
    - We can use the same approach as approach 1 but now the array is much smaller.
    - PEXT is part of the x86 BMI2 instruction set.
    - On some AMD architectures, PEXT is implemented in microcode, so it is not performant.
4) Magic bitboards
    - Same idea as PEXT, but implemented in software.
    - uses something called a magic number to modify the index reliably so it shift everything to the left most
        - We don't care if they switch the order or even flip the bits as long as it's done reliably
    - magic numbers:
        - sparse magic numbers are random numbers with only 1/8th of the bits set.
        - why sparse magic numbers? The more bits set, more carry chain propogation in the multiplication, and more information loss

