import { useEffect, useState } from "react";
import { money, percent, kindLabels, statusLabels } from "./format";
import BalanceCheckin from "./BalanceCheckIn";
import DebtEditForm from "./DebtEditForm";
import PaymentForm from "./PaymentForm";
import PaymentHistory from "./PaymentHistory";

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

    const replaceDebt = (updated) => {
        setDebts(debts.map((x) => (x.id === updated.id ? updated : x)));
        setVersion((v) => v + 1);
    };

    useEffect(() => {
        fetch("/api/debts")
            .then((res) => (res.ok ? res.json() : []))
            .then(setDebts);
    }, []);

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
            setDebts([...debts, data]);
            setForm(emptyForm);
        } else {
            setErrors(data.errors || ["Something went wrong"]);
        }
    };

    return (
        <section>
            <h2>Debts</h2>

            {debts.length === 0 && <p>No debts yet. Add your first one below.</p>}

            <ul className="debt-list">
                {debts.map((d) => (
                    <li key={d.id} className="debt-card">
                        <div className="debt-summary">
                            <strong>{d.name}</strong>
                            <span className="debt-balance">{money(d.current_balance)}</span>
                        </div>
                        <p className="debt-meta">
                            {kindLabels[d.kind]} · {percent(d.interest_rate)} APR · {statusLabels[d.status]} · {Math.round(d.progress * 100)}% thawed
                        </p>
                        <PaymentForm debt={d} onPaid={replaceDebt} />
                        <PaymentHistory debt={d} version={version} onChanged={replaceDebt} />
                        <BalanceCheckin debt={d} onChecked={replaceDebt} />
                        <DebtEditForm debt={d} onSaved={replaceDebt} />
                    </li>
                ))}
            </ul>

            <h3>Add a debt</h3>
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
            </form>

            {errors.length > 0 && (
                <ul>{errors.map((msg) => <li key={msg}>{msg}</li>)}</ul>
            )}
        </section>
    );
}