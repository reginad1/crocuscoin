import { money, percent, kindLabels, statusLabels } from "./format";
import PaymentForm from "./PaymentForm";
import PaymentHistory from "./PaymentHistory";
import BalanceCheckin from "./BalanceCheckIn";
import DebtEditForm from "./DebtEditForm";

export default function DebtCard({ debt, version, onChanged }) {
    const toggleFocus = async () => {
        const res = await fetch(`/api/debts/${debt.id}`, {
            method: "PATCH",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ debt: { focused: !debt.focused } }),
        });
        if (res.ok) onChanged(await res.json());
    };

    return (
        <li className="debt-card">
            <div className="debt-summary">
                <strong>{debt.name}</strong>
                <span className="debt-balance">{money(debt.current_balance)}</span>
            </div>
            <p className="debt-meta">
                {kindLabels[debt.kind]} · {percent(debt.interest_rate)} APR · {statusLabels[debt.status]} · {Math.round(debt.progress * 100)}% thawed
            </p>
            {debt.status === "active" && (
                <button type="button" onClick={toggleFocus}>
                    {debt.focused ? "Take out of focus" : "Focus on this"}
                </button>
            )}
            <PaymentForm debt={debt} onPaid={onChanged} />
            <PaymentHistory debt={debt} version={version} onChanged={onChanged} />
            <BalanceCheckin debt={debt} onChecked={onChanged} />
            <DebtEditForm debt={debt} onSaved={onChanged} />
        </li>
    );
}