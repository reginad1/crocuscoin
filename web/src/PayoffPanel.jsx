import { useEffect, useState } from "react";
import { money, monthYear } from "./format";

const json = { "Content-Type": "application/json" };

const plural = (n, word) => `${n} ${word}${n === 1 ? "" : "s"}`;

const when = (result) =>
    result.payoff_on ? monthYear(result.payoff_on) : "Not at these payments";

// how much better "after" is than "before", in plain words
const improvement = (before, after) => {
    if (!after?.months) return null;
    if (!before?.months) return "gets you to zero";

    const monthsSaved = before.months - after.months;
    const interestSaved = Number(before.total_interest) - Number(after.total_interest);
    const parts = [];
    if (monthsSaved > 0) parts.push(`${plural(monthsSaved, "month")} sooner`);
    if (interestSaved >= 1) parts.push(`about ${money(interestSaved)} less interest`);
    return parts.length ? parts.join(" · ") : null;
};

function Banner({ title, data, extra }) {
    const { current, with_extra, snowball, avalanche } = data;
    const gain = with_extra ? improvement(current, with_extra) : null;

    return (
        <div className="payoff-banner">
            <h3>{title}</h3>
            <p className="payoff-date">{when(current)}</p>
            <p className="debt-meta">at your current payments</p>

            <ul className="payoff-lines">
                {with_extra && (
                    <li>
                        With {money(extra)} extra: <strong>{when(with_extra)}</strong>
                        {gain && <> ({gain})</>}
                    </li>
                )}
                <li>
                    Snowball: <strong>{when(snowball)}</strong>
                    {snowball.payoff_on && <> · {money(snowball.total_interest)} interest</>}
                </li>
                <li>
                    Avalanche: <strong>{when(avalanche)}</strong>
                    {avalanche.payoff_on && <> · {money(avalanche.total_interest)} interest</>}
                </li>
            </ul>
        </div>
    );
}

export default function PayoffPanel({ debts, version }) {
    const [saved, setSaved] = useState(null); // the household's saved extra
    const [extra, setExtra] = useState("");   // what's typed in the box
    const [plan, setPlan] = useState(null);
    const [error, setError] = useState("");

    useEffect(() => {
        fetch("/api/strategy")
            .then((res) => (res.ok ? res.json() : null))
            .then((s) => {
                if (!s) return;
                setSaved(s.extra_monthly_payment);
                setExtra(String(Number(s.extra_monthly_payment)));
            });
    }, []);

    // recalculate when the typed amount, the debts, or the strategy change
    useEffect(() => {
        if (saved === null) return;

        const timer = setTimeout(async () => {
            const amount = extra === "" ? "0" : extra;
            const res = await fetch(`/api/payoff?extra=${encodeURIComponent(amount)}`);
            const data = await res.json();
            if (res.ok) {
                setPlan(data);
                setError("");
            } else {
                setError((data.errors || ["Something went wrong"]).join(", "));
            }
        }, 300);

        return () => clearTimeout(timer);
    }, [extra, saved, debts, version]);

    const save = async () => {
        const res = await fetch("/api/strategy", {
            method: "PATCH",
            headers: json,
            body: JSON.stringify({ household: { extra_monthly_payment: extra === "" ? 0 : extra } }),
        });
        const data = await res.json();
        if (res.ok) {
            setSaved(data.extra_monthly_payment);
            setError("");
        } else {
            setError((data.errors || ["Something went wrong"]).join(", "));
        }
    };

    const unsaved = saved !== null && Number(extra || 0) !== Number(saved);

    if (!debts.some((d) => d.status === "active")) return null;

    return (
        <section>
            <h2>Payoff estimates</h2>

            <form onSubmit={(e) => e.preventDefault()}>
                <label>Extra per month, on top of your usual payments
                    <input type="number" step="0.01" min="0" value={extra} onChange={(e) => setExtra(e.target.value)} />
                </label>
                {unsaved && <button type="button" onClick={save}>Save as our extra</button>}
            </form>
            {unsaved && <p className="debt-meta">Just trying this out. It isn't saved until you save it.</p>}
            {error && <p role="alert">{error}</p>}

            {plan && (
                <div className="payoff-grid">
                    {plan.scenarios.focus ? (
                        <Banner title="In focus" data={plan.scenarios.focus} extra={Number(plan.extra)} />
                    ) : (
                        <div className="payoff-banner">
                            <h3>In focus</h3>
                            <p className="debt-meta">Focus on a few debts to see a date for them.</p>
                        </div>
                    )}
                    {plan.scenarios.all && (
                        <Banner title="Everything" data={plan.scenarios.all} extra={Number(plan.extra)} />
                    )}
                </div>
            )}

            <p className="debt-meta">
                These are estimates. They assume your rates stay the same, you pay on schedule, and
                no new charges. A balance check-in keeps the starting point honest.
            </p>
        </section>
    );
}