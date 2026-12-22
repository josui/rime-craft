# data-render-as-you-fetch

Start independent requests together, before or at the top of the render tree, so that no child waits for its parent's data to begin its own fetch.

## Why

When each component fetches on mount, requests form a waterfall: parent fetches → child mounts → child fetches. Each step waits for the previous one, so latencies add up.

## Bad

```tsx
// UserPosts mounts, and starts fetching, only after the user has arrived
function UserProfile({ userId }: { userId: string }) {
  const { data: user } = useSWR(`/api/users/${userId}`, fetchUser)
  if (!user) return <Skeleton />
  return (
    <>
      <h1>{user.name}</h1>
      <UserPosts userId={userId} />
    </>
  )
}
```

```tsx
// A new Promise on every render: the Suspense fallback keeps coming back
function UserProfile({ userId }: { userId: string }) {
  const user = use(fetchUser(userId))
  return <h1>{user.name}</h1>
}
```

## Good

```tsx
// Both hooks run in the same render, so both requests start together
function UserProfile({ userId }: { userId: string }) {
  const { data: user } = useSWR(`/api/users/${userId}`, fetchUser)
  const { data: posts } = useSWR(`/api/users/${userId}/posts`, fetchPosts)
  return (
    <>
      {user ? <h1>{user.name}</h1> : <Skeleton />}
      {posts ? <PostList posts={posts} /> : <Skeleton />}
    </>
  )
}
```

```tsx
// Requests start in the event handler; state keeps the same Promises across renders
type Profile = { user: Promise<User>; posts: Promise<Post[]> }

function UserPicker({ userIds }: { userIds: string[] }) {
  const [profile, setProfile] = useState<Profile | null>(null)

  function open(id: string) {
    setProfile({ user: fetchUser(id), posts: fetchPosts(id) })
  }

  return (
    <>
      {userIds.map((id) => (
        <button key={id} onClick={() => open(id)}>{id}</button>
      ))}
      {profile && (
        <ErrorBoundary fallback={<LoadError />}>
          <Suspense fallback={<Skeleton />}>
            <UserDetails userPromise={profile.user} />
          </Suspense>
          <Suspense fallback={<Skeleton />}>
            <UserPosts postsPromise={profile.posts} />
          </Suspense>
        </ErrorBoundary>
      )}
    </>
  )
}

function UserDetails({ userPromise }: { userPromise: Promise<User> }) {
  const user = use(userPromise)
  return <h1>{user.name}</h1>
}
```

## Notes

A Promise passed to `use` must be the same instance on every render. Create it in an event handler, a route loader, a Server Component, or a cache. `.then()` returns a new Promise, so chain it where the Promise is created. A rejected Promise goes to the nearest Error Boundary; `use` cannot sit inside `try`/`catch`.

To start even earlier, warm the cache on hover or in the route loader with TanStack Query's `prefetchQuery` or SWR's `preload`.
