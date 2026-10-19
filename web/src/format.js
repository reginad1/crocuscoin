export const money = (n) =>
    new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(n);

export const percent = (n) => `${Number(n)}%`;

export const kindLabels = {
    card: "Credit card",
    loan: "Loan",
    mortgage: "Mortgage",
    other: "Other",
};

export const statusLabels = {
    active: "Thawing",
    paid_off: "Bloomed 🌷",
};

export const shortDate = (iso) =>
    new Date(`${iso}T00:00:00`).toLocaleDateString("en-US", {
        month: "short",
        day: "numeric",
        year: "numeric",
    });

export const monthYear = (iso) =>
    new Date(`${iso}T00:00:00`).toLocaleDateString("en-US", { month: "short", year: "numeric" });