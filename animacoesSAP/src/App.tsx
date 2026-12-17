import { useEffect, useRef, useState } from "react";
import Fallback from "./components/Fallback";
import Splash from "./components/Splash";

/**
 * Casca web do SAP Animation Lab.
 *
 * O laboratório em si é um app Flutter/Dart (projeto em sap_animation_lab/). Esta página apenas
 * hospeda o build web dele (public/lab -> dist/lab) em tela cheia. Se o bundle não existir no
 * servidor, mostra uma tela de fallback com o catálogo e as instruções para rodar o projeto.
 */
const LAB_URL = "lab/index.html";

type Status = "checking" | "ready" | "unavailable";

export default function App() {
  const [status, setStatus] = useState<Status>("checking");
  const [shown, setShown] = useState(false);
  const frame = useRef<HTMLIFrameElement>(null);

  // 1) confirma que o bundle do Flutter realmente está sendo servido
  useEffect(() => {
    const ctrl = new AbortController();
    (async () => {
      try {
        const r = await fetch(LAB_URL, { cache: "no-cache", signal: ctrl.signal });
        const html = r.ok ? await r.text() : "";
        setStatus(html.includes("flutter_bootstrap.js") ? "ready" : "unavailable");
      } catch {
        if (!ctrl.signal.aborted) setStatus("unavailable");
      }
    })();
    return () => ctrl.abort();
  }, []);

  // 2) esconde a splash assim que o engine do Flutter criar a superfície de desenho
  useEffect(() => {
    if (status !== "ready") return;
    let tries = 0;
    let done: number | undefined;
    const id = window.setInterval(() => {
      tries++;
      let up = false;
      try {
        up = !!frame.current?.contentDocument?.querySelector("flt-glass-pane");
      } catch {
        up = tries > 30;
      }
      if (up || tries > 150) {
        window.clearInterval(id);
        done = window.setTimeout(() => setShown(true), 700);
      }
    }, 200);
    return () => {
      window.clearInterval(id);
      if (done) window.clearTimeout(done);
    };
  }, [status]);

  return (
    <div className="fixed inset-0 bg-[#0B0B10]">
      {status === "unavailable" && <Fallback />}
      {status === "ready" && (
        <iframe
          ref={frame}
          src={LAB_URL}
          title="SAP Animation Lab (Flutter)"
          className="absolute inset-0 h-full w-full border-0"
          allow="fullscreen; autoplay"
        />
      )}
      {status !== "unavailable" && (
        <div
          className={`absolute inset-0 transition-opacity duration-700 ${
            shown ? "pointer-events-none opacity-0" : "opacity-100"
          }`}
        >
          <Splash />
        </div>
      )}
    </div>
  );
}
