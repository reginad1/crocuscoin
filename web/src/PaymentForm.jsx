import { useState } from "react";
import { money } from "./format";

const today = () => new Date().toLocaleDateString("en-CA"); // YYYY-MM-DD, local time

export default function PaymentForm({ debt, onPaid }) {
    const [amount, setAmount] = useState("");
    const [interest, setInterest] = useState("");
    const [paidOn, setPaidOn] = useState(today());
    const [errors, setErrors] = useState([]);

    const submit = async (e) => {
        e.preventDefault();
        setErrors([]);

        const contribution = { amount, paid_on: paidOn };
        if (interest !== "") contribution.interest_amount = interest;

        const res = await fetch(`/api/debts/${debt.id}/contributions`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ contribution }),
        });
        const data = await res.json();

        if (res.ok) {
            onPaid(data.debt);
            setAmount("");
            setInterest("");
            setPaidOn(today());
        } else {
            setErrors(data.errors || ["Something went wrong"]);
        }
    };

    return (
        <form onSubmit={submit}>
            <label>Payment <input type="number" step="0.01" min="0.01" value={amount} onChange={(e) => setAmount(e.target.value)} required /></label>
            <label>Interest portion
                <input
                    type="number" step="0.01" min="0" value={interest}
                    onChange={(e) => setInterest(e.target.value)}
                    placeholder={`~${money(debt.estimated_monthly_interest)} (estimate)`}
                />
            </label>
            <label>Date <input type="date" value={paidOn} onChange={(e) => setPaidOn(e.target.value)} required /></label>
            <button type="submit">Log payment</button>
            {errors.length > 0 && <ul>{errors.map((msg) => <li key={msg}>{msg}</li>)}</ul>}
        </form>
    );
}