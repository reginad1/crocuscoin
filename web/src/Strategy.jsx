import { useEffect, useState } from "react";

const labels = {
    snowball: "Snowball (smallest balance first)",
    avalanche: "Avalanche (highest interest rate first)",
};

const json = { "Content-Type": "application/json" };

export default function Strategy({ debts, onApplied, onChanged }) {
    const [settings, setSettings] = useState(null);
    const [error, setError] = useState("");

    const load = () =>
        fetch("/api/strategy")
            .then((res) => (res.ok ? res.json() : null))
            .then(setSettings);

    // refetch when debts change, since balances can change the suggestion
    useEffect(() => { load(); }, [debts]);

    const save = async (changes) => {
        setError("");
        const res = await fetch("/api/strategy", {
            method: "PATCH",
            headers: json,
            body: JSON.stringify({ household: changes }),
        });
        const data = await res.json();
        if (res.ok) {
            setSettings(data);
            onChanged?.();
        } else setError((data.errors || ["Something went wrong"]).join(", "));
    };

    const apply = async () => {
        const res = await fetch("/api/strategy/apply", { method: "POST" });
        if (res.ok) {
            setSettings(await res.json());
            onApplied();
        }
    };

    if (!settings || debts.length === 0) return null;

    const nameFor = (id) => debts.find((d) => d.id === id)?.name;
    const suggestedNames = settings.suggested_ids.map(nameFor).filter(Boolean);

    const focusedIds = debts.filter((d) => d.focused && d.status === "active").map((d) => d.id);
    const inSync =
        settings.suggested_ids.length === focusedIds.length &&
        settings.suggested_ids.every((id) => focusedIds.includes(id));

    return (
        <section>
            <h2>Strategy</h2>

            <form onSubmit={(e) => e.preventDefault()}>
                <label>Method
                    <select value={settings.strategy} onChange={(e) => save({ strategy: e.target.value })}>
                        {Object.entries(labels).map(([value, label]) => (
                            <option key={value} value={value}>{label}</option>
                        ))}
                    </select>
                </label>
                <label>How many to focus on
                    <select value={settings.focus_count} onChange={(e) => save({ focus_count: Number(e.target.value) })}>
                        {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map((n) => (
                            <option key={n} value={n}>{n}</option>
                        ))}
                    </select>
                </label>
            </form>

            <p>
                {suggestedNames.length > 0
                    ? <>Suggested focus: <strong>{suggestedNames.join(", ")}</strong></>
                    : "Nothing to focus on right now."}
            </p>

            {suggestedNames.length > 0 && (inSync
                ? <p>Your focus already matches the suggestion. 🌷</p>
                : <button type="button" onClick={apply}>Use this suggestion</button>)}

            {error && <p role="alert">{error}</p>}
        </section>
    );
}