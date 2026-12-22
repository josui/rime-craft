# perf-memo-strategy

Check whether the project runs React Compiler, then choose: with it, write plain code; without it, memoize only what is measurably expensive.

## Check first

React Compiler is on when the build config contains one of these:

- Vite: `reactCompilerPreset()`, `babel-plugin-react-compiler`, or `react({ compiler: ... })`
- Next.js: `reactCompiler: true`
- Expo: on by default from SDK 54

React 19 alone does not turn it on.

## Bad

```tsx
// Trivial expression: overhead and noise, with or without the compiler
const fullName = useMemo(() => `${firstName} ${lastName}`, [firstName, lastName])
```

## Good

```tsx
// With React Compiler
const sorted = [...items].sort(byScore)

// Without it, when the work is genuinely expensive
const sorted = useMemo(() => [...items].sort(byScore), [items])
```

## Notes

**With the compiler**, `useMemo` / `useCallback` remain an escape hatch for precise control, mainly a value used as an Effect dependency. Leave memoization already in the code in place: removing it can change the compiled output.

**Without it**, `React.memo` pays off for a component that re-renders often with the same props, and only when every object and function prop is stable too.

**Turning the compiler on** is recommended by React for new apps. In an existing project it is a project decision: propose it to the user, outside the current change.
