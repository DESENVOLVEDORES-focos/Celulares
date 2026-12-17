/** Tela de carregamento exibida enquanto o app Flutter (CanvasKit) inicializa. */
export default function Splash() {
  return (
    <div className="flex h-full w-full flex-col items-center justify-center gap-6 bg-[#0B0B10] px-6 text-center">
      <div className="sap-vinyl relative h-28 w-28 rounded-full shadow-[0_0_60px_rgba(255,77,109,0.35)]">
        <div
          className="absolute inset-0 rounded-full"
          style={{
            background:
              "repeating-radial-gradient(circle at center, #1b1b21 0 2px, #0c0c10 2px 4px), conic-gradient(from 20deg, transparent, rgba(255,255,255,.18), transparent 30%, transparent 55%, rgba(255,255,255,.14), transparent 80%)",
            backgroundBlendMode: "screen",
          }}
        />
        <div className="absolute left-1/2 top-1/2 h-11 w-11 -translate-x-1/2 -translate-y-1/2 rounded-full bg-gradient-to-br from-[#FF4D6D] to-[#FF9E64]" />
        <div className="absolute left-1/2 top-1/2 h-2 w-2 -translate-x-1/2 -translate-y-1/2 rounded-full bg-[#0B0B10]" />
      </div>
      <div className="space-y-2">
        <p className="font-mono text-[11px] tracking-[0.25em] text-[#FF4D6D]">SONDAUDIOPLAY · LABORATÓRIO</p>
        <h1 className="text-2xl font-bold tracking-tight text-white">SAP Animation Lab</h1>
        <p className="text-sm text-white/60">Carregando o app Flutter (CanvasKit)…</p>
      </div>
    </div>
  );
}
