import { money, percent, kindLabels, statusLabels } from "./format";
import PaymentForm from "./PaymentForm";
import PaymentHistory from "./PaymentHistory";
import BalanceCheckin from "./BalanceCheckIn";
import DebtEditForm from "./DebtEditForm";

export default function DebtCard({ debt, version, onChanged, onDeleted }) {
    const toggleFocus = async () => {
        const res = await fetch(`/api/debts/${debt.id}`, {
            method: "PATCH",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ debt: { focused: !debt.focused } }),
        });
        if (res.ok) onChanged(await res.json());
    };

    const remove = async () => {
        const ok = window.confirm(
            `Delete "${debt.name}"? Its payment history goes with it, and this can't be undone.`
        );
        if (!ok) return;

        const res = await fetch(`/api/debts/${debt.id}`, { method: "DELETE" });
        if (res.ok) onDeleted(debt.id);
    };

    const toggleRoll = async () => {
        const res = await fetch(`/api/debts/${debt.id}`, {
            method: "PATCH",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ debt: { roll_payment_on_payoff: !debt.roll_payment_on_payoff } }),
        });
        if (res.ok) onChanged(await res.json());
    };

    return (
        <li className="debt-card">
            <div className="debt-summary">
                <strong>{debt.name}</strong>
                <span className="debt-summary-right">
                    <span className="debt-balance">{money(debt.current_balance)}</span>
                    <button type="button" className="icon-button" onClick={remove} aria-label={`Delete ${debt.name}`} title="Delete debt">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                            <path d="M3 6h18" />
                            <path d="M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2" />
                            <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6" />
                            <path d="M10 11v6M14 11v6" />
                        </svg>
                    </button>
                </span>
            </div>
            <p className="debt-meta">
                {kindLabels[debt.kind]} · {percent(debt.interest_rate)} APR · {statusLabels[debt.status]} · {Math.round(debt.progress * 100)}% thawed
            </p>
            {debt.status === "active" && (
                <button type="button" onClick={toggleFocus}>
                    {debt.focused ? "Take out of focus" : "Focus on this"}
                </button>
            )}
            {debt.status === "active" && debt.focused && (
                <label className="check">
                    <input type="checkbox" checked={debt.roll_payment_on_payoff} onChange={toggleRoll} />
                    When this is paid off, roll its payment onto the next focused debt
                </label>
            )}
            <PaymentForm debt={debt} onPaid={onChanged} />
            <PaymentHistory debt={debt} version={version} onChanged={onChanged} />
            <BalanceCheckin debt={debt} onChecked={onChanged} />
            <DebtEditForm debt={debt} onSaved={onChanged} />
        </li>
    );
}