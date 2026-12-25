document.addEventListener("DOMContentLoaded", () => {
  const lista = document.querySelector("[data-atleta-federacoes]");
  const adicionar = document.querySelector("#adicionar-federacao");
  if (!lista || !adicionar) return;

  const federacoes = JSON.parse(lista.dataset.atletaFederacoes);
  const seletor = document.querySelector("#federacao_select");
  const numeroRegistro = document.querySelector("#federacao_numero");

  function renderizar() {
    lista.replaceChildren();

    federacoes.forEach((registro, indice) => {
      if (!registro.removida) {
        const item = document.createElement("div");
        item.className = "d-flex align-items-center justify-content-between border rounded p-2 mb-2";
        const nome = document.createElement("span");
        nome.textContent = `${registro.nome ?? "Federação"} · Nº ${registro.numero ?? ""}`;
        const remover = document.createElement("button");
        remover.type = "button";
        remover.className = "btn btn-outline-danger btn-sm";
        remover.textContent = "Remover";
        remover.addEventListener("click", () => {
          if (registro.id) registro.removida = true;
          else federacoes.splice(indice, 1);
          renderizar();
        });
        item.append(nome, remover);
        lista.append(item);
      }

      const campos = registro.id
        ? (registro.removida ? { id: registro.id, _destroy: "1" } : {})
        : { federacao_id: registro.federacao_id, numero: registro.numero };

      Object.entries(campos).forEach(([campo, valor]) => {
        const input = document.createElement("input");
        input.type = "hidden";
        input.name = `atleta[atleta_federacoes_attributes][${indice}][${campo}]`;
        input.value = valor;
        lista.append(input);
      });
    });
  }

  adicionar.addEventListener("click", () => {
    const federacaoId = seletor.value;
    const numero = numeroRegistro.value.trim();
    if (!federacaoId || !numero) {
      window.alert("Selecione uma federação e informe o número.");
      return;
    }
    if (federacoes.some(registro => !registro.removida && String(registro.federacao_id) === federacaoId)) {
      window.alert("Esta federação já foi adicionada.");
      return;
    }

    federacoes.push({ federacao_id: federacaoId, nome: seletor.selectedOptions[0].text, numero });
    renderizar();

    window.bootstrap.Modal.getInstance(document.querySelector("#basicModal"))?.hide();
    seletor.value = "";
    numeroRegistro.value = "";
  });

  renderizar();
});
