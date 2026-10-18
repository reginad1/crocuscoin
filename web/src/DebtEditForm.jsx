import { useState } from "react";
import { kindLabels } from "./format";

const fieldsFrom = (d) => ({
    name: d.name ?? "",
    kind: d.kind ?? "other",
    starting_balance: d.starting_balance ?? "",
    interest_rate: d.interest_rate ?? "",
    min_monthly_payment: d.min_monthly_payment ?? "",
    planned_monthly_payment: d.planned_monthly_payment ?? "",
    due_day: d.due_day ?? "",
    credit_limit: d.credit_limit ?? "",
    payment_mode: d.payment_mode ?? "manual",
});

export default function DebtEditForm({ debt, onSaved }) {
    const [open, setOpen] = useState(false);
    const [form, setForm] = useState(fieldsFrom(debt));
    const [errors, setErrors] = useState([]);

    const change = (field) => (e) => setForm({ ...form, [field]: e.target.value });

    const openForm = () => {
        setForm(fieldsFrom(debt));
        setErrors([]);
        setOpen(true);
    };

    const submit = async (e) => {
        e.preventDefault();
        setErrors([]);

        const res = await fetch(`/api/debts/${debt.id}`, {
            method: "PATCH",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ debt: form }),
        });
        const data = await res.json();

        if (res.ok) {
            onSaved(data);
            setOpen(false);
        } else {
            setErrors(data.errors || ["Something went wrong"]);
        }
    };

    if (!open) {
        return <button type="button" onClick={openForm}>Edit details</button>;
    }

    return (
        <form onSubmit={submit}>
            <label>Name <input value={form.name} onChange={change("name")} required /></label>
            <label>Type
                <select value={form.kind} onChange={change("kind")}>
                    {Object.entries(kindLabels).map(([value, label]) => (
                        <option key={value} value={value}>{label}</option>
                    ))}
                </select>
            </label>
            <label>Starting balance <input type="number" step="0.01" min="0" value={form.starting_balance} onChange={change("starting_balance")} required /></label>
            <label>APR % <input type="number" step="0.001" min="0" value={form.interest_rate} onChange={change("interest_rate")} /></label>
            <label>Minimum payment <input type="number" step="0.01" min="0" value={form.min_monthly_payment} onChange={change("min_monthly_payment")} /></label>
            <label>Planned monthly payment <input type="number" step="0.01" min="0" value={form.planned_monthly_payment} onChange={change("planned_monthly_payment")} /></label>
            <label>Due day of month <input type="number" min="1" max="31" value={form.due_day} onChange={change("due_day")} /></label>
            <label>Credit limit (cards) <input type="number" step="0.01" min="0" value={form.credit_limit} onChange={change("credit_limit")} /></label>
            <label>Logging
                <select value={form.payment_mode} onChange={change("payment_mode")}>
                    <option value="manual">Manual</option>
                    <option value="automatic">Automatic</option>
                </select>
            </label>
            <button type="submit">Save changes</button>
            <button type="button" onClick={() => setOpen(false)}>Cancel</button>
            {errors.length > 0 && <ul>{errors.map((msg) => <li key={msg}>{msg}</li>)}</ul>}
        </form>
    );
}