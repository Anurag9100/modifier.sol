What is a modifier?

A modifier is a reusable piece of code that you can attach to functions to run common pre- and/or post-logic around the function body. Think of them like function wrappers — they check conditions (or run logic) and then either allow the function to continue or revert/alter behavior.

Modifiers improve readability and help avoid repeating the same checks (e.g., access control, validations, rate-limits) across many functions.

Syntax & basic shape
modifier onlyOwner() {
    require(msg.sender == owner, "Not owner");
    _; // placeholder for the function body
}


The special token _ marks where the wrapped function’s body will be executed.

Anything before _ runs before the function body; anything after _ runs after the function body.

Example use:

function setValue(uint x) external onlyOwner {
    value = x;
}

How modifiers execute (flow)

Given modifier M { pre; _; post; } and function f() M { body; }, execution order:

pre

body (the function implementation)

post

You can also place _ multiple times inside a modifier — the function body will be inserted at each _ location (rarely used but allowed).

Types of modifiers (common patterns)
1. Access control — onlyOwner
address public owner;

modifier onlyOwner() {
    require(msg.sender == owner, "Only owner");
    _;
}

2. Input validation
modifier validAmount(uint amount) {
    require(amount > 0, "Zero amount");
    _;
}

3. State-based gating
enum State { Init, Active, Closed }
State public state;

modifier onlyWhenActive() {
    require(state == State.Active, "Not active");
    _;
}

4. Reentrancy guard (classic modifier pattern)
uint private locked = 1;
modifier nonReentrant() {
    require(locked == 1, "Reentrant");
    locked = 2;
    _;
    locked = 1;
}


This prevents a function from being re-entered during its execution. (OpenZeppelin’s ReentrancyGuard is preferred in production.)

5. Parameterized modifier
modifier onlyRole(bytes32 role) {
    require(hasRole(role, msg.sender), "Missing role");
    _;
}

Examples with explanation
Example 1 — pre-check only
modifier onlyAbove(uint min) {
    require(msg.value >= min, "Insufficient value");
    _;
}
function buy() external payable onlyAbove(1 ether) {
    // function runs only if msg.value >= 1 ether
}

Example 2 — pre and post logic
modifier logGas() {
    uint before = gasleft();
    _;
    uint after = gasleft();
    emit GasUsed(before - after);
}


Here the function executes between before and after, allowing you to measure gas consumed.

Where can you attach modifiers?

You attach modifiers to functions. They can be used on external, public, internal, etc., functions.

They also can be used on fallback and receive functions.

(Avoid making assertions about constructors across versions unless you check your compiler version — safe practice is to use modifiers on functions.)

Modifiers vs helper functions

Modifiers are syntactic sugar; the compiler inlines the modifier code at call sites (i.e., it’s not a runtime hook like middleware). You can often implement the same behavior by calling a private/helper function at the start of each function. But modifiers make code cleaner and declarative:

Use modifiers for short checks/wrappers.

Prefer functions when logic is long or when you want testable units.

Gas & compilation notes

Modifier body is effectively inlined into every function that uses it. That increases the function bytecode size and gas cost for deployment and for each call (the check runs during execution).

Because they are inlined, putting very heavy logic inside a modifier will bloat all functions that use it — prefer lightweight checks.

Declaring a modifier constant/view/pure is not applicable; modifiers cannot be declared view or pure. (They can call view/pure functions though.)

Using require with custom error types (Solidity custom errors) saves gas vs long revert strings.

Best practices

Keep modifier logic simple — small checks that are unlikely to change.

Use descriptive names (onlyOwner, onlyWhenPaused, ensurePayment).

Prefer OpenZeppelin-proven implementations for common guards (Ownable, ReentrancyGuard, Pausable).

Avoid repeated heavy code inside modifiers; if logic is heavy, prefer helper functions invoked explicitly.

Be careful with ordering when stacking multiple modifiers — they execute in the order written.

Don’t rely solely on modifiers for security — complement with careful code design and tests.

Stacking modifiers: order matters
function f() onlyOwner onlyWhenActive external { ... }


Execution order is onlyOwner then onlyWhenActive then the function body. If you reverse them, checks occur in reversed order. Post-logic of modifiers executes in reverse order relative to pre-logic (because each modifier wraps the next).

Advanced: multiple _ tokens

You can use _ more than once:

modifier twice() {
    // before first
    _;
    // between
    _;
    // after second
}


The function body will be inserted in both places. This is exotic and rarely needed.

Common pitfalls & gotchas

Expensive modifiers: putting loops or heavy storage ops in modifiers will increase gas for every function that uses them.

Wrong ordering: when stacking modifiers, you may unintentionally allow a function to pass a check because an earlier modifier changed state.

Relying on modifiers for complex state transitions can make logic hard to reason about — prefer explicit state machine functions for complex flows.

Reentrancy: a naive modifier that updates state after _ can leave code vulnerable. For reentrancy guards, always set guard before _ and reset after _. Use OpenZeppelin’s implementation.

Example: Good pattern — Ownable + Reentrancy
contract Example {
    address public owner;
    uint private locked = 1;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier nonReentrant() {
        require(locked == 1, "Reentrant");
        locked = 2;
        _;
        locked = 1;
    }

    function withdraw() external onlyOwner nonReentrant {
        // safe withdraw logic
    }
}


Note stacking order: onlyOwner runs first, then nonReentrant. If you need reentrancy guard to protect the whole function, ensure nonReentrant sets state before any call.

When to replace modifiers

If you need to call the same check at arbitrary points within a function (not just at beginning/end), use helper functions instead.

If checks are conditional and complex, inline them or use well-tested libraries.

Short checklist to use modifiers safely

Keep them short and deterministic.

Prefer require/custom errors for clear revert reasons.

Test modifier stacking and any pre/post state changes thoroughly.

Use audited libraries for common patterns.
