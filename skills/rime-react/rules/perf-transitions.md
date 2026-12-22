# perf-transitions

Keep input responsive during an expensive re-render: defer the value with `useDeferredValue`, or mark the state update with `startTransition`.

## Why

A normal `setState` render cannot be interrupted, so typing waits for the slow list to finish. A deferred render runs in the background and gives way to the next keystroke.

Only **rendering** is deferred. The function passed to `startTransition` runs immediately, so heavy computation inside it still blocks. Put that work in the render of the deferred component.

## Bad

```tsx
// filter() runs in the event, before the browser can paint the keystroke,
// and results duplicates what query already determines
function handleChange(e: React.ChangeEvent<HTMLInputElement>) {
  setQuery(e.target.value)
  startTransition(() => {
    setResults(allItems.filter((item) => item.name.includes(e.target.value)))
  })
}
```

## Good

```tsx
function SearchPage() {
  const [query, setQuery] = useState('')
  const deferredQuery = useDeferredValue(query)
  const isStale = query !== deferredQuery

  return (
    <>
      <input value={query} onChange={(e) => setQuery(e.target.value)} />
      <div style={{ opacity: isStale ? 0.6 : 1 }}>
        <ResultsList query={deferredQuery} />
      </div>
    </>
  )
}

// memo lets the urgent render skip the list (React Compiler does this for you)
const ResultsList = memo(function ResultsList({ query }: { query: string }) {
  const results = allItems.filter((item) => item.name.includes(query))
  return <ul>{results.map((item) => <li key={item.id}>{item.name}</li>)}</ul>
})
```

```tsx
// You own the setter and nothing else must update urgently: use a transition
const [isPending, startTransition] = useTransition()

function selectTab(next: Tab) {
  startTransition(() => setTab(next))
}
```

## Notes

State that controls a text input updates outside the transition. After an `await` inside a transition, wrap later `set` calls in another `startTransition`.

Use these for renders that are slow in practice. For thousands of rows, virtualize the list first.
