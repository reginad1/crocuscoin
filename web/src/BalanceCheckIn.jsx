import { useState } from "react";
import { money } from "./format";

export default function BalanceCheckin({ debt, onChecked }) {
    const [open, setOpen] = useState(false);
    const [balance, setBalance] = useState("");
    const [note, setNote] = useState("");
    const [errors, setErrors] = useState([]);

    const difference = balance === "" ? null : Number(balance) - Number(debt.current_balance);

    const submit = async (e) => {
        e.preventDefault();
        setErrors([]);

        const res = await fetch(`/api/debts/${debt.id}/balance_adjustments`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ balance_adjustment: { new_balance: balance, note } }),
        });
        const data = await res.json();

        if (res.ok) {
            onChecked(data.debt);
            setBalance("");
            setNote("");
            setOpen(false);
        } else {
            setErrors(data.errors || ["Something went wrong"]);
        }
    };

    if (!open) {
        return <button type="button" onClick={() => setOpen(true)}>Update balance</button>;
    }

    return (
        <form onSubmit={submit}>
            <label>Balance on my statement
                <input type="number" step="0.01" min="0" value={balance} onChange={(e) => setBalance(e.target.value)} required />
            </label>
            {difference !== null && !Number.isNaN(difference) && (
                <p>That's {difference === 0 ? "no change" : `${difference > 0 ? "+" : ""}${money(difference)}`} from the app's {money(debt.current_balance)}.</p>
            )}
            <label>Note (optional)
                <input value={note} onChange={(e) => setNote(e.target.value)} placeholder="interest, a fee, new charges…" />
            </label>
            <button type="submit">Save balance</button>
            <button type="button" onClick={() => setOpen(false)}>Cancel</button>
            {errors.length > 0 && <ul>{errors.map((msg) => <li key={msg}>{msg}</li>)}</ul>}
        </form>
    );
}