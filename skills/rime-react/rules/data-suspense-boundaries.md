# data-suspense-boundaries

Give each independently loading region its own loading state, so the rest of the page shows at once.

## Why

One loading gate at the top holds back every pixel until the slowest request finishes. With a boundary per region, the frame and the fast sections appear immediately and slow ones fill in.

## Bad

```tsx
// Header and Footer wait for data they do not use
function Page() {
  const { data, isPending } = useQuery(reportQuery)
  if (isPending) return <Spinner />
  return (
    <>
      <Header />
      <Report data={data!} />
      <Footer />
    </>
  )
}
```

## Good

```tsx
function Page() {
  return (
    <>
      <Header />
      <ErrorBoundary fallback={<LoadError />}>
        <Suspense fallback={<ReportSkeleton />}>
          <ReportSection />
        </Suspense>
      </ErrorBoundary>
      <Footer />
    </>
  )
}

function ReportSection() {
  const { data } = useSuspenseQuery(reportQuery)
  return <Report data={data} />
}
```

## Notes

**What triggers Suspense on the client**: `lazy`, `use` with a cached Promise, and Suspense-enabled hooks such as TanStack Query's `useSuspenseQuery`. A fetch in an Effect, or `useQuery` / `useSWR` with default options, does not; there, move the hook and its `isPending` / `isLoading` check down into the region itself.

**`async` components run only in Server Components** (e.g. Next.js App Router). In a Vite SPA, use the form above.

Several `useSuspenseQuery` calls in one component run one after another; use `useSuspenseQueries` for independent requests.

Place boundaries where the design has separate regions, and size each skeleton like its content so nothing jumps. Regions that should appear together share one boundary.
