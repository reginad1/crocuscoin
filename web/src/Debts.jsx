import { useEffect, useState } from "react";
import DebtCard from "./DebtCard";
import Strategy from "./Strategy";
import PayoffPanel from "./PayoffPanel";
import { kindLabels } from "./format";

const emptyForm = {
    name: "",
    kind: "card",
    current_balance: "",
    interest_rate: "",
    min_monthly_payment: "",
    due_day: "",
    payment_mode: "manual",
};

export default function Debts() {
    const [debts, setDebts] = useState([]);
    const [form, setForm] = useState(emptyForm);
    const [errors, setErrors] = useState([]);
    const [version, setVersion] = useState(0);

    const loadDebts = () =>
        fetch("/api/debts")
            .then((res) => (res.ok ? res.json() : []))
            .then(setDebts);

    useEffect(() => { loadDebts(); }, []);

    const replaceDebt = (updated) => {
        setDebts((current) => current.map((x) => (x.id === updated.id ? updated : x)));
        setVersion((v) => v + 1);
    };

    const removeDebt = (id) => {
        setDebts((current) => current.filter((x) => x.id !== id));
        setVersion((v) => v + 1);
    };

    const change = (field) => (e) => setForm({ ...form, [field]: e.target.value });

    const submit = async (e) => {
        e.preventDefault();
        setErrors([]);

        // leave out blank fields so Rails uses its defaults
        const debt = Object.fromEntries(Object.entries(form).filter(([, v]) => v !== ""));

        const res = await fetch("/api/debts", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ debt }),
        });
        const data = await res.json();

        if (res.ok) {
            setDebts((current) => [...current, data]);
            setForm(emptyForm);
        } else {
            setErrors(data.errors || ["Something went wrong"]);
        }
    };

    const active = debts.filter((d) => d.status === "active");
    const inFocus = active.filter((d) => d.focused);
    const everythingElse = active.filter((d) => !d.focused);
    const bloomed = debts.filter((d) => d.status === "paid_off");

    const card = (d) => (
        <DebtCard key={d.id} debt={d} version={version} onChanged={replaceDebt} onDeleted={removeDebt} />
    );

    return (
        <>
            <PayoffPanel debts={debts} version={version} />
            <Strategy debts={debts} onApplied={loadDebts} onChanged={() => setVersion((v) => v + 1)} />

            <section>
                <h2>In focus</h2>
                {inFocus.length === 0
                    ? <p>Nothing in focus yet. Pick a few debts below, or use the strategy suggestion above.</p>
                    : <ul className="debt-list">{inFocus.map(card)}</ul>}
            </section>

            <section>
                <h2>Everything else</h2>
                {everythingElse.length === 0
                    ? <p>No other debts yet.</p>
                    : <ul className="debt-list">{everythingElse.map(card)}</ul>}
            </section>

            {bloomed.length > 0 && (
                <section>
                    <h2>Bloomed 🌷</h2>
                    <ul className="debt-list">{bloomed.map(card)}</ul>
                </section>
            )}

            <section>
                <h2>Add a debt</h2>
                <form onSubmit={submit}>
                    <label>Name <input value={form.name} onChange={change("name")} required /></label>
                    <label>Type
                        <select value={form.kind} onChange={change("kind")}>
                            {Object.entries(kindLabels).map(([value, label]) => (
                                <option key={value} value={value}>{label}</option>
                            ))}
                        </select>
                    </label>
                    <label>Balance <input type="number" step="0.01" value={form.current_balance} onChange={change("current_balance")} required /></label>
                    <label>APR % <input type="number" step="0.001" value={form.interest_rate} onChange={change("interest_rate")} /></label>
                    <label>Minimum payment <input type="number" step="0.01" value={form.min_monthly_payment} onChange={change("min_monthly_payment")} /></label>
                    <label>Due day of month <input type="number" min="1" max="31" value={form.due_day} onChange={change("due_day")} /></label>
                    <label>Logging
                        <select value={form.payment_mode} onChange={change("payment_mode")}>
                            <option value="manual">Manual</option>
                            <option value="automatic">Automatic</option>
                        </select>
                    </label>
                    <button type="submit">Add debt</button>
                    {errors.length > 0 && <ul>{errors.map((msg) => <li key={msg}>{msg}</li>)}</ul>}
                </form>
            </section>
        </>
    );
}