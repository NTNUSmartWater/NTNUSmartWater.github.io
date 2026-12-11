---
title: "Digitale verktøy og programvareutvikling"
lang: nb
permalink: /nb/resources/digital-tools/
parent: resources
# Cards are shown in alphabetical order of title.
sort_blurbs: true
blurbs:
  - title: "DigiH2O-Platform"
    url: "https://github.com/NTNUSmartWater/DigiH2O-Platform"
    licence: "GPL-3.0"
    projects: ["/projects/digiwater/"]
    text: "DigiH2O-Platform er utviklet i samarbeid med Ålesund kommune. Det er en nettbasert plattform, driftet fra en Windows-server, som gir ferdig oppsatt hydrodynamisk simulering og vannkvalitetssimulering basert på den åpne modellpakken Delft3D FM. Kobling til nedbørfeltsmodellen wflow er delvis implementert i en utviklingsgren. Målet er å gjøre simuleringsbasert scenarioanalyse tilgjengelig for brukere som kommunale vannforsyningsledere, som kanskje mangler ressursene og kompetansen som trengs for å utvikle slike modeller og arbeidsflyter fra kildekoden alene. Den beslektede HydroAI Platform er en nettapplikasjon for flere brukere fra gruppen som i tillegg har modellkalibrering og nedbørfeltshydrologi."
    resources:
      - label: "Delft3D FM"
        url: "https://oss.deltares.nl/web/delft3dfm"
      - label: "wflow"
        url: "https://deltares.github.io/Wflow.jl/"
      - label: "HydroAI Platform"
        url: "https://github.com/Lam-V-Nguyen/HydroAI-Platform"
  - title: "HWQSS"
    text: "Et tidligere verktøy fra gruppen for hydrodynamisk simulering og vannkvalitetssimulering. Gruppens første hydrodynamiske vannkvalitetsmodell for Brusdalsvatnet ble laget med GEMSS (Generalized Environmental Modeling System for Surfacewaters) i KLIMAFORSK-prosjektet."
    publications: ["https://doi.org/10.3390/w11030527"]
    resources:
      - label: "Prosjektet Klimaendringer og vannbåren sykdom"
        url: "/projects/climate-waterborne-illness/"
---

En viktig del av gruppens forskning er å utvikle og validere digitale verktøy for overvåking, modellering og styring av vannsystemer. Noen av verktøyene er offentlig tilgjengelige, mens andre kan gjøres tilgjengelige etter avtale.

Gruppen publiserer verktøyene med åpen kildekode på [GitHub](https://github.com/NTNUSmartWater).

{% include blurbs.html %}
