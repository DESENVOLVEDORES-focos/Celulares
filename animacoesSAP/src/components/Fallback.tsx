import { catalog } from "../lab/catalog";

function hue(n: number) {
  return `hsl(${(n * 47) % 360} 85% 62%)`;
}

/**
 * Exibida apenas quando o bundle web do Flutter (pasta lab/) não está disponível no servidor,
 * por exemplo se só o index.html for publicado. O app real é o projeto Flutter em sap_animation_lab/.
 */
export default function Fallback() {
  return (
    <div className="h-full w-full overflow-y-auto bg-[#0B0B10]">
      <div className="mx-auto max-w-5xl px-5 py-10">
        <p className="font-mono text-[11px] tracking-[0.25em] text-[#FF4D6D]">SONDAUDIOPLAY · LABORATÓRIO</p>
        <h1 className="mt-2 text-3xl font-bold tracking-tight text-white sm:text-4xl">SAP Animation Lab</h1>
        <p className="mt-3 max-w-2xl text-sm leading-relaxed text-white/65">
          Laboratório com <strong className="text-white">{catalog.length} experiências reais</strong> de animação e navegação
          (Artistas → Álbuns → Músicas), escrito em <strong className="text-white">Flutter/Dart</strong>. Cada experiência é um
          módulo independente em <code className="rounded bg-white/10 px-1.5 py-0.5 text-[12px]">sap_animation_lab/lib/animations/</code>.
        </p>

        <div className="mt-6 rounded-2xl border border-amber-400/30 bg-amber-400/10 p-4 text-sm text-amber-100">
          O preview web compilado do app (pasta <code className="rounded bg-black/30 px-1">lab/</code>) não foi encontrado neste
          servidor. Rode o projeto Flutter localmente:
        </div>

        <pre className="mt-3 overflow-x-auto rounded-2xl border border-white/10 bg-black/50 p-4 font-mono text-[13px] leading-relaxed text-emerald-200">
{`cd sap_animation_lab
flutter pub get
flutter run -d chrome      # ou: flutter run  (celular/emulador)

# testes automáticos (toques e arrastos aleatórios em todas as experiências)
flutter test`}
        </pre>

        <h2 className="mt-10 text-lg font-bold text-white">As {catalog.length} experiências</h2>
        <div className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {catalog.map((c) => (
            <div
              key={c.n}
              className="rounded-2xl border border-white/10 bg-white/[0.04] p-4"
              style={{ borderLeft: `4px solid ${hue(c.n)}` }}
            >
              <div className="flex items-center justify-between">
                <span className="font-mono text-lg font-bold" style={{ color: hue(c.n) }}>
                  {String(c.n).padStart(2, "0")}
                </span>
                <span className="rounded-full bg-white/10 px-2 py-0.5 text-[10px] uppercase tracking-wider text-white/70">
                  {c.category}
                </span>
              </div>
              <h3 className="mt-1 text-sm font-semibold text-white">{c.title}</h3>
              <p className="mt-1 text-xs leading-relaxed text-white/60">{c.idea}</p>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
