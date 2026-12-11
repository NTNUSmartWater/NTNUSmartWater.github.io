---
title: "Digitale verktøy og programvareutvikling"
description: "Programvare fra Smart Water Lab for modellering av vannsystemer, blant annet DigiH2O-Platform for hydrodynamisk simulering og vannkvalitetssimulering med Delft3D FM."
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
    text: "DigiH2O-Platform er en nettbasert plattform, driftet fra en Windows-server, som gir ferdig oppsatt hydrodynamisk simulering og vannkvalitetssimulering basert på den åpne modellpakken Delft3D FM. Kobling til den hydrologiske modellpakken wflow er under utvikling. Plattformen er utviklet i samarbeid med Ålesund kommune, med mål om å gjøre simuleringsbasert scenarioanalyse tilgjengelig for brukere som kommunale vannforsyningsledere, som kanskje mangler de spesialiserte ressursene og kapasiteten som trengs for å bygge slike arbeidsflyter fra rådata og kildekode. Etterfølgeren HydroAI Platform er en nettapplikasjon for flere brukere som i tillegg har modellkalibrering og nedbørfeltshydrologi."
    resources:
      - label: "Delft3D FM"
        url: "https://oss.deltares.nl/web/delft3dfm"
      - label: "wflow"
        url: "https://deltares.github.io/Wflow.jl/"
      - label: "HydroAI Platform"
        url: "https://github.com/Lam-V-Nguyen/HydroAI-Platform"
  - title: "HWQSS"
    projects: ["/projects/climate-waterborne-illness/"]
    text: "Et tidligere verktøy fra gruppen for hydrodynamisk simulering og vannkvalitetssimulering. Gruppens første hydrodynamiske vannkvalitetsmodell for Brusdalsvatnet ble laget med GEMSS (Generalized Environmental Modeling System for Surfacewaters) i KLIMAFORSK-prosjektet."
    publications: ["https://doi.org/10.3390/w11030527"]
---

En viktig del av gruppens forskning er å utvikle og validere digitale verktøy for overvåking, modellering og styring av vannsystemer. Noen av verktøyene er offentlig tilgjengelige på [GitHub](https://github.com/NTNUSmartWater), mens andre kan gjøres tilgjengelige etter avtale.

{% include blurbs.html %}
