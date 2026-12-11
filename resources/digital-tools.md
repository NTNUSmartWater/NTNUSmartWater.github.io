---
title: "Digital tools & software development"
description: "Smart Water Lab software for modelling water systems, including DigiH2O-Platform for hydrodynamic and water quality simulation with Delft3D FM."
lang: en
permalink: /resources/digital-tools/
parent: resources
# Cards are shown in alphabetical order of title.
sort_blurbs: true
blurbs:
  - title: "DigiH2O-Platform"
    url: "https://github.com/NTNUSmartWater/DigiH2O-Platform"
    licence: "GPL-3.0"
    projects: ["/projects/digiwater/"]
    text: "DigiH2O-Platform is a web-based platform deployed from a Windows server which provides turnkey hydrodynamic and water quality simulation built on the open-source modelling suite Delft3D FM. Coupling with the wflow hydrological modelling suite is under development. The platform was developed in cooperation with Ålesund municipality with the goal of making simulation-based scenario analysis accessible to users such as municipal water supply managers, who may lack the specialised resources and capacity necessary to implement such workflows from raw data and source code. The successor HydroAI Platform is a multi-user web application that adds model calibration and catchment hydrology."
    resources:
      - label: "Delft3D FM"
        url: "https://oss.deltares.nl/web/delft3dfm"
      - label: "wflow"
        url: "https://deltares.github.io/Wflow.jl/"
      - label: "HydroAI Platform"
        url: "https://github.com/Lam-V-Nguyen/HydroAI-Platform"
  - title: "HWQSS"
    projects: ["/projects/climate-waterborne-illness/"]
    text: "An earlier hydrodynamic water quality simulation tool from the group. The group's first hydrodynamic water quality model of Brusdalsvatnet was built with GEMSS (Generalized Environmental Modeling System for Surfacewaters) in the KLIMAFORSK project."
    publications: ["https://doi.org/10.3390/w11030527"]
---

A major focus of the group's research is developing and validating digital tools for monitoring, modelling and controlling water systems. Some of these tools are publicly distributed on [GitHub](https://github.com/NTNUSmartWater), and others may be available by agreement.

{% include blurbs.html %}
