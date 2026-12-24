# pd-design-team

**Un equipo de diseño para tu agente de IA.** 16 skills que planean, diseñan, escriben, revisan su propio
trabajo y te dicen qué no pudieron revisar. Gratis, licencia MIT.

[![Una luz recorre dieciséis objetos, uno por skill. Enciende al líder, el contrato compartido y los nueve especialistas que este trabajo necesita, y deja cinco apagados](.github/assets/team.gif)](https://github.com/JuanColoradoV/pd-design-team/blob/main/.github/assets/launch.mp4)

[Ver el video de 30 segundos (en inglés)](https://github.com/JuanColoradoV/pd-design-team/blob/main/.github/assets/launch.mp4) · [Abrir el ejemplo completo](examples/pantry-meal-planner/) · [Read in English](README.md)

## Instalación

En Claude Code:

```
/plugin marketplace add JuanColoradoV/pd-design-team
/plugin install pd-design-team@pd-design-team
```

En Codex, Antigravity, Gemini CLI o Cursor (también cubre Claude Code, así que usa una opción o la otra, no ambas):

```bash
git clone https://github.com/JuanColoradoV/pd-design-team.git
cd pd-design-team && scripts/install.sh
```

Luego pide algo:

> Usa pd-design-lead para rediseñar nuestro flujo de checkout.

Pregunta lo que necesita, propone el equipo más pequeño que resuelva el trabajo y espera tu aprobación antes de
escribir un archivo.

## Qué recibes

**Archivos reales, en tu repo.** Investigación, flujos, specs de pantallas con todos sus estados, textos, specs
visuales, QA y handoff para desarrollo, todo en `docs/design/`. Pantallas en Figma o Pencil cuando el agente
está conectado, o un mock en código hecho con tus propios componentes y tokens.

![Tres pantallas del ejemplo, una app de recetas ficticia: planificador semanal, selector de recetas y lista de compras](.github/assets/files.jpg)

**Un recibo del trabajo.** El reporte de QA dice qué se revisó, qué se encontró y qué no se probó.

![Un reporte de QA impreso. Se revisaron usabilidad, contraste, tamaño de los objetivos y diseño contra spec. Encontró 0 problemas críticos, 0 altos, 5 medios y 4 bajos. Lector de pantalla, escaneo automático y recorrido con teclado figuran como no probados. Veredicto: aprobado con condiciones](.github/assets/receipt.jpg)

Las dos imágenes salen de [`examples/pantry-meal-planner`](examples/pantry-meal-planner/), un trabajo completo
sobre una app ficticia. Ahí también están el plan, los errores y la retro.

## Qué lo hace distinto

- **Se conecta a tu design system real.** Usa tus estilos tipográficos, tokens y variantes de componentes
  reales, y nunca inventa nombres. Si falta algo, registra el vacío, usa la pieza real más cercana y el
  equipo de sistema decide si se agrega.
- **Trabaja con archivos, no con chat.** Cada especialista lee sus artefactos de entrada y escribe uno de
  salida con un encabezado estándar en `docs/design/`. Cualquier modelo puede retomar donde otro quedó.
- **Honesto por diseño.** La investigación separa hallazgos de supuestos y exige fuentes con fecha para
  afirmaciones de mercado. QA reporta las revisiones que hizo y lo que no probó, en vez de declarar conformidad. Nadie reporta una
  auditoría que no pudo hacer.
- **Evalúa y se adapta.** Cada trabajo empieza revisando qué herramientas están conectadas y qué puede
  hacer el modelo (visión, subagentes, búsqueda web), y planea con alternativas explícitas. Cada trabajo
  termina con una retrospectiva que guarda las lecciones del proyecto en `LEARNINGS.md`, y todos los
  especialistas las leen la próxima vez.
- **La accesibilidad es el piso.** WCAG 2.2 AA por defecto, aplicada en cada disciplina y no al final, y
  heurísticas de usabilidad en cada revisión de QA.
- **Paquetes de dominio.** Los dominios regulados se conectan con paquetes (incluye uno de salud y una
  plantilla). Las revisiones regulatorias solo corren si el proyecto las declara.
- **Hecho para probarse contra modelos.** Una suite de 53 escenarios de comportamiento permite comprobar
  si un modelo nuevo de verdad sigue el contrato; los resultados van en `evals/results/`.

## Cómo usarlo

Para cualquier cosa que toque más de una disciplina, empieza con el líder:

> Usa pd-design-lead para rediseñar nuestro flujo de checkout.

En un proyecto nuevo, el líder primero crea `docs/design/PROJECT.md` con el producto, los usuarios, dónde
vive el design system, la herramienta de diseño, el tracker, la analítica, los paquetes de dominio, el
cumplimiento normativo y el idioma. Deduce lo que puede y solo pregunta lo que falta. Luego propone el
flujo de trabajo más pequeño que resuelva la tarea y espera tu aprobación.

Para una tarea de una sola disciplina, llama directamente al especialista:

> Usa pd-ux-writing para reescribir los mensajes de error del formulario de registro.

> Usa pd-ux-qa para auditar la accesibilidad de estas pantallas.

Las skills están escritas en inglés, pero responden en el idioma en que les hables y escriben los textos
del producto en los idiomas que declare `PROJECT.md`.

La lista de las skills está en el [README en inglés](README.md#the-team).

## Herramientas de diseño

Figma, código, Pencil y el modo sin herramienta están probados en la práctica (en Pencil, la lectura está
verificada y la escritura sale de la documentación oficial). Los adaptadores de Penpot, Sketch y Framer
salen de la documentación: dibujar directo en el canvas necesita el MCP oficial de esa herramienta y, si no
está conectado, el equipo cae a código o a specs. Agregar una herramienta es copiar `tools/_template.md`.

## Más sobre la instalación

<details>
<summary>Dónde quedan los archivos, actualizaciones, ajustes de Codex y claude.ai</summary>

Instala en `~/.claude/skills` para Claude Code y en `~/.agents/skills`, que comparten Codex, Antigravity,
Gemini CLI y Cursor. También quita sus instalaciones anteriores de `~/.codex/skills` y `~/.gemini/skills`,
donde una segunda copia puede duplicar o tapar la actual. El IDE independiente de Antigravity necesita
`scripts/install.sh antigravity`. Puedes elegir un solo entorno (`scripts/install.sh claude`), instalar en un proyecto (`--dir ./.claude/skills`), copiar en vez de enlazar (`--copy`) o desinstalar
(`--uninstall`). Con symlinks, un `git pull` actualiza todos los entornos a la vez.

**Después de actualizar un agente o este repo**, corre `python3 scripts/doctor.py`. Revisa cada entorno y
avisa si hay enlaces rotos, copias viejas o duplicados, sin cambiar nada.

**Codex 0.176 en adelante** le muestra al modelo los nombres de las skills sin sus descripciones, así que
puede no elegirlas por su cuenta. Llámalas por nombre ("usa pd-design-lead") o pon
`omit_skill_descriptions = false` en `[features]` de `~/.codex/config.toml`.

**Skills subidas** (por ejemplo en claude.ai): `scripts/package.sh` genera un zip por skill y uno con
todo en `dist/`. Todos los especialistas cargan `pd-foundations`, así que súbelo (junto con
`pd-design-lead`) con los especialistas que quieras. Lo que subes no se actualiza solo: vuelve a subirlo
en cada versión, porque Claude Code puede cargarlo junto a tu copia local.

</details>

## Contribuir

Lee [CONTRIBUTING.md](CONTRIBUTING.md), el [código de conducta](CODE_OF_CONDUCT.md), la
[política de seguridad](SECURITY.md) y la [declaración de accesibilidad](ACCESSIBILITY.md). En resumen: mantén las skills genéricas (los datos de cada
proyecto van en su `PROJECT.md`), corre `python3 scripts/validate.py` y agrega o actualiza un escenario
de evaluación para cualquier comportamiento que cambies.

## Quién lo hizo

Soy [Juan Colorado](https://juancoloradov.github.io/portfolio/). Diseño productos y también los construyo. Los
equipos de diseño son confiables porque alguien revisa cada paso. Un agente con un solo prompt grande se salta
eso, así que le di un equipo. Si te sirve, una estrella ayuda
a que otras personas lo encuentren. Si algo falla, [abre un issue](https://github.com/JuanColoradoV/pd-design-team/issues).

## Licencia

[MIT](LICENSE)
