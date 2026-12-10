// Turns a list of in-page links into an accessible tab interface.
// Without JavaScript, the links jump to each section and every section stays visible.
(function () {
  "use strict";

  document.querySelectorAll("[data-tabs]").forEach(function (root) {
    var list = root.querySelector(".tab-list");
    if (!list) return;
    var tabs = Array.prototype.slice.call(list.querySelectorAll("a[href^='#']"));
    var panels = tabs.map(function (tab) {
      return document.getElementById(decodeURIComponent(tab.hash.slice(1)));
    });
    if (tabs.length < 2 || panels.some(function (panel) { return !panel; })) return;

    list.setAttribute("role", "tablist");
    tabs.forEach(function (tab, index) {
      tab.parentElement.setAttribute("role", "presentation");
      tab.setAttribute("role", "tab");
      tab.setAttribute("aria-controls", panels[index].id);
      panels[index].setAttribute("role", "tabpanel");
      panels[index].setAttribute("aria-labelledby", tab.id);
      panels[index].tabIndex = 0;
    });

    function select(index, focus, updateHash) {
      tabs.forEach(function (tab, i) {
        var selected = i === index;
        tab.setAttribute("aria-selected", selected ? "true" : "false");
        tab.tabIndex = selected ? 0 : -1;
        panels[i].hidden = !selected;
      });
      if (focus) tabs[index].focus();
      if (updateHash && window.history && history.replaceState) {
        history.replaceState(null, "", "#" + panels[index].id);
      }
    }

    function indexFromHash() {
      return panels.findIndex(function (panel) { return "#" + panel.id === location.hash; });
    }

    tabs.forEach(function (tab, index) {
      tab.addEventListener("click", function (event) {
        event.preventDefault();
        select(index, false, true);
      });
      tab.addEventListener("keydown", function (event) {
        var target = { ArrowRight: index + 1, ArrowLeft: index - 1, Home: 0, End: tabs.length - 1 }[event.key];
        if (target === undefined) return;
        event.preventDefault();
        select((target + tabs.length) % tabs.length, true, true);
      });
    });

    window.addEventListener("hashchange", function () {
      var index = indexFromHash();
      if (index >= 0) select(index, false, false);
    });

    root.classList.add("tabs-ready");
    select(Math.max(0, indexFromHash()), false, false);
  });
})();
