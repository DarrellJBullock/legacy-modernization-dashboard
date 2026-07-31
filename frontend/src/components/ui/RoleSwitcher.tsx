import { ChevronDown, UserCircle2 } from "lucide-react";
import { useState } from "react";
import { useRole } from "../../hooks/useRole";
import { ROLE_DESCRIPTIONS, ROLE_NAMES, type RoleName } from "../../lib/roles";

export function RoleSwitcher() {
  const { role, setRole } = useRole();
  const [open, setOpen] = useState(false);

  return (
    <div className="relative">
      <button
        onClick={() => setOpen((o) => !o)}
        className="flex items-center gap-2 rounded-lg border border-base-600/60 bg-base-800/60 px-3 py-2 text-sm text-slate-200 hover:bg-base-700/60 transition-colors"
        aria-haspopup="listbox"
        aria-expanded={open}
      >
        <UserCircle2 size={16} className="text-accent-blue" />
        <span className="hidden sm:inline font-medium">{role}</span>
        <ChevronDown size={14} className="text-slate-500" />
      </button>

      {open && (
        <>
          <div className="fixed inset-0 z-10" onClick={() => setOpen(false)} />
          <div
            role="listbox"
            className="absolute right-0 z-20 mt-2 w-72 rounded-lg border border-base-600/60 bg-base-850 shadow-glass p-1.5"
          >
            <p className="px-2.5 py-1.5 text-[11px] font-semibold uppercase tracking-wider text-slate-500">Demo role</p>
            {ROLE_NAMES.map((r: RoleName) => (
              <button
                key={r}
                role="option"
                aria-selected={r === role}
                onClick={() => {
                  setRole(r);
                  setOpen(false);
                }}
                className={
                  "block w-full rounded-md px-2.5 py-2 text-left text-sm transition-colors " +
                  (r === role ? "bg-accent-blue/15 text-accent-blue" : "text-slate-300 hover:bg-base-700/60")
                }
              >
                <span className="font-medium">{r}</span>
                <span className="block text-[11px] text-slate-500">{ROLE_DESCRIPTIONS[r]}</span>
              </button>
            ))}
          </div>
        </>
      )}
    </div>
  );
}
