import { useEffect, useState } from "react";
import Debts from "./Debts";
import Household from "./Household";


export default function App() {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch("/api/me")
      .then((res) => (res.ok ? res.json() : null))
      .then(setUser)
      .catch(() => setUser(null))
      .finally(() => setLoading(false));
  }, []);

  const logout = async () => {
    await fetch("/api/logout", { method: "DELETE" });
    setUser(null);
  };

  const inviteToken = new URLSearchParams(window.location.search).get("invite");
  const signInHref = inviteToken
    ? `/auth/google_oauth2?invite=${encodeURIComponent(inviteToken)}`
    : "/auth/google_oauth2";

  if (loading) return <p>Loading…</p>;

  if (!user) {
    return (
      <main>
        <h1>Crocus Coin 🌷</h1>
        {inviteToken && <p>You've been invited to join a household.</p>}
        <a href={signInHref}>Sign in with Google</a>
      </main>
    );
  }

  return (
    <main>
      <header>
        <h1>Hi, {user.name}!</h1>
        <button onClick={logout}>Log out</button>
      </header>
      <Household />
      <Debts />
    </main>
  );
}