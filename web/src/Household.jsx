import { useEffect, useState } from "react";

export default function Household() {
    const [household, setHousehold] = useState(null);
    const [email, setEmail] = useState("");
    const [link, setLink] = useState("");
    const [errors, setErrors] = useState([]);

    const load = () =>
        fetch("/api/household")
            .then((res) => (res.ok ? res.json() : null))
            .then(setHousehold);

    useEffect(() => { load(); }, []);

    const invite = async (e) => {
        e.preventDefault();
        setErrors([]);
        setLink("");

        const res = await fetch("/api/invitations", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ invitation: { email } }),
        });
        const data = await res.json();

        if (res.ok) {
            setLink(data.link);
            setEmail("");
            load();
        } else {
            setErrors(data.errors || ["Something went wrong"]);
        }
    };

    if (!household) return null;

    return (
        <section>
            <h2>{household.name}</h2>

            <ul>
                {household.members.map((m) => (
                    <li key={m.id}>{m.name} ({m.email})</li>
                ))}
                {household.pending_invitations.map((i) => (
                    <li key={`invite-${i.id}`}>{i.email}: invited, hasn't joined yet</li>
                ))}
            </ul>

            <form onSubmit={invite}>
                <label>Invite someone by email
                    <input type="email" value={email} onChange={(e) => setEmail(e.target.value)} required />
                </label>
                <button type="submit">Create invite link</button>
            </form>

            {link && (
                <p>
                    Send them this link (it works once, and only for that email):<br />
                    <input readOnly value={link} size={60} onFocus={(e) => e.target.select()} />
                    <button type="button" onClick={() => navigator.clipboard.writeText(link)}>Copy</button>
                </p>
            )}

            {errors.length > 0 && <ul>{errors.map((msg) => <li key={msg}>{msg}</li>)}</ul>}
        </section>
    );
}