const DATA_URL = 'tasks.json';
const REFRESH_MS = 15_000;

const MONTHS = ['Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'];
const DAYS   = ['Dom','Lun','Mar','Mié','Jue','Vie','Sáb'];
const TYPES  = { parcial: 'tag-parcial', entrega: 'tag-entrega', reunion: 'tag-reunion', revision: 'tag-revision' };

let currentDate = new Date();

document.addEventListener('DOMContentLoaded', () => {
    fetchData();
    setInterval(fetchData, REFRESH_MS);
});

function fmtTime(iso) {
    const d = new Date(iso);
    return d.toLocaleString('es-AR', { day:'2-digit', month:'2-digit', hour:'2-digit', minute:'2-digit' });
}

function pad(n) { return n < 10 ? '0' + n : '' + n; }

// ─── Fetch ───
async function fetchData() {
    try {
        const res = await fetch(DATA_URL + '?_=' + Date.now());
        if (!res.ok) throw new Error('HTTP ' + res.status);
        const data = await res.json();
        render(data);
    } catch (err) {
        document.getElementById('events-list').innerHTML = `<div class="empty">⚠️ Error: ${err.message}</div>`;
    }
}

function render(data) {
    if (data.updated)
        document.getElementById('update-time').textContent = 'Actualizado: ' + fmtTime(data.updated);

    renderEvents(data.events || []);
    renderSteps(data.steps || []);
    renderCalendar(data.events || []);
}

// ─── Events ───
function renderEvents(events) {
    const el = document.getElementById('events-list');
    if (!events.length) { el.innerHTML = '<div class="empty">Sin eventos próximos</div>'; return; }

    const sorted = events
        .filter(e => e.date)
        .sort((a, b) => a.date.localeCompare(b.date))
        .slice(0, 3);

    el.innerHTML = sorted.map((e, i) => {
        const d = new Date(e.date + 'T12:00:00');
        const tagClass = TYPES[e.type] || 'tag-default';
        return `
            <div class="item" tabindex="0" data-idx="${i}">
                <div class="date-badge">
                    <span class="day">${pad(d.getDate())}</span>
                    <span class="mon">${MONTHS[d.getMonth()].slice(0,3)}</span>
                </div>
                <div class="info">
                    <div class="title">${e.title}</div>
                    ${e.desc ? `<div class="desc">${e.desc}</div>` : ''}
                </div>
                <span class="tag ${tagClass}">${e.type || 'evento'}</span>
            </div>
        `;
    }).join('');
}

// ─── Steps ───
function renderSteps(steps) {
    const el = document.getElementById('steps-list');
    if (!steps.length) { el.innerHTML = '<div class="empty">Sin pasos pendientes</div>'; return; }

    const sorted = steps.slice(0, 3);

    el.innerHTML = sorted.map((s, i) => `
        <div class="step-item" tabindex="0" data-idx="${i}">
            <div>
                <div class="proj">${s.project || 'General'}</div>
                <div class="title">${s.title}</div>
                ${s.desc ? `<div class="desc">${s.desc}</div>` : ''}
            </div>
        </div>
    `).join('');
}

// ─── Calendar ───
function renderCalendar(events) {
    const el = document.getElementById('calendar');

    const year = currentDate.getFullYear();
    const month = currentDate.getMonth();

    const first = new Date(year, month, 1).getDay(); // 0=Sun
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    const daysInPrev = new Date(year, month, 0).getDate();

    const today = new Date();

    // Map event dates
    const eventDates = {};
    for (const e of events) {
        if (!e.date) continue;
        const parts = e.date.split('-');
        if (parts.length === 3) {
            // YYYY-MM-DD format
            const m = parseInt(parts[1]) - 1;
            const d = parseInt(parts[2]);
            if (m === month || (currentDate.month === undefined)) {
                if (m === month) {
                    eventDates[d] = eventDates[d] || [];
                    eventDates[d].push(e.type || 'evento');
                }
            }
        }
    }

    let html = `
        <div class="cal-header">
            <h3>${MONTHS[month]} ${year}</h3>
            <div class="nav">
                <span class="nav-btn" tabindex="0" role="button" onclick="prevMonth()">‹</span>
                <span class="nav-btn" tabindex="0" role="button" onclick="nextMonth()">›</span>
            </div>
        </div>
        <div class="cal-grid" tabindex="-1">
    `;

    // Day names
    for (let i = 0; i < 7; i++) {
        html += `<div class="day-name">${DAYS[i]}</div>`;
    }

    // Previous month days
    const startOffset = first === 0 ? 7 : first;
    for (let i = startOffset - 1; i > 0; i--) {
        html += `<div class="day other">${daysInPrev - i + 1}</div>`;
    }

    // Current month
    for (let d = 1; d <= daysInMonth; d++) {
        const isToday = d === today.getDate() && month === today.getMonth() && year === today.getFullYear();
        const hasEv = eventDates[d];
        const types = hasEv ? [...new Set(hasEv)].join(' ') : '';
        html += `<div class="day${isToday ? ' today' : ''}${hasEv ? ' has-event ' + types : ''}">${d}</div>`;
    }

    // Next month days to fill grid
    const total = startOffset + daysInMonth;
    const remaining = (7 - (total % 7)) % 7;
    for (let d = 1; d <= remaining; d++) {
        html += `<div class="day other">${d}</div>`;
    }

    html += '</div>';
    el.innerHTML = html;
}

// ─── Calendar navigation (needed globally) ───
window.prevMonth = () => {
    currentDate.setMonth(currentDate.getMonth() - 1);
    currentDate = new Date(currentDate);
    fetchData();
};
window.nextMonth = () => {
    currentDate.setMonth(currentDate.getMonth() + 1);
    currentDate = new Date(currentDate);
    fetchData();
};
