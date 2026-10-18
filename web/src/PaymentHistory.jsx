import { useEffect, useState } from "react";
import { money, shortDate } from "./format";

export default function PaymentHistory({ debt, version, onChanged }) {
    const [open, setOpen] = useState(false);
    const [payments, setPayments] = useState([]);

    useEffect(() => {
        if (!open) return;
        fetch(`/api/debts/${debt.id}/contributions`)
            .then((res) => (res.ok ? res.json() : []))
            .then(setPayments);
    }, [open, debt.id, version]);

    const remove = async (id) => {
        if (!window.confirm("Delete this payment? The principal portion goes back onto your balance.")) return;

        const res = await fetch(`/api/contributions/${id}`, { method: "DELETE" });
        if (res.ok) {
            const data = await res.json();
            onChanged(data.debt);
        }
    };

    return (
        <div>
            <button type="button" onClick={() => setOpen(!open)}>
                {open ? "Hide history" : "Payment history"}
            </button>

            {open && (
                payments.length === 0 ? (
                    <p>No payments logged yet.</p>
                ) : (
                    <ul className="history-list">
                        {payments.map((p) => (
                            <li key={p.id}>
                                {shortDate(p.paid_on)}{p.source === "auto" ? " (auto)" : ""}: {money(p.amount)}
                                {" "}({money(p.principal)} principal, {money(p.interest_amount)} interest)
                                {" "}<button type="button" onClick={() => remove(p.id)}>Delete</button>
                            </li>
                        ))}
                    </ul>
                )
            )}
        </div>
    );
}