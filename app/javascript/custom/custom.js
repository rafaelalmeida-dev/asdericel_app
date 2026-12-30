$(document).ready(function () {

  $('.keyup').keyup(function () {
    $(this).val($(this).val().toUpperCase());
  });

  $('.downcase').keyup(function () {
    $(this).val($(this).val().toLowerCase());
  });

  $('.letra_sistema').mask('Z', {
    translation: {
      'Z': {
        pattern: /[a-zA-Z]/, optional: false
      }
    }
  });

  $('.uf').mask('ZZ', {
    translation: {
      'Z': {
        pattern: /[a-zA-Z]/, optional: false
      }
    }
  });

  $('.cep').mask('00000-000');
  $('.data').mask('00/00/0000');
  $('.cpf').mask('000.000.000-00');
  $('.cpf-numeros').mask('00000000000');
  $('.cnpj').mask("00.000.000/0000-00");
  $('.telefone').mask("(00) 00000-0000");
  $('.telefone_fixo').mask("(00)0000-0000");
  const mascaraTelefoneInstituicao = (valor) =>
    valor.replace(/\D/g, "").length > 10 ? "(00) 00000-0000" : "(00) 0000-00009";
  $(".telefone-instituicao").mask(mascaraTelefoneInstituicao, {
    onKeyPress: (valor, evento, campo, opcoes) => campo.mask(mascaraTelefoneInstituicao(valor), opcoes)
  });
  $('.numeros').mask('###000', { reverse: true });
  $('.vida-util-anos').mask("000", { reverse: true });
  $('.percentual-residual').mask("00%", { reverse: true });
  $('.latitude').mask('99.999999');
  $('.longitude').mask('-999.999999');
  $('.processo_sei').mask('0000.000000/0000-00');
  $('.ano').mask('0000');
  $('.data_competencia').mask('00-0000');
  $('.tanque').mask('000');
  $('.portas').mask('0');
  $('.passageiro').mask('000');
  $('.cref').mask('000000-A/AA');
  $('.inep').mask('00000000');


  $('form').submit(function () {
    var cpfField = $('.cpf'); // Seleciona o campo CPF
    var cpfValue = cpfField.val(); // Obtém o valor do campo

    // Verifica se o CPF tem algum valor antes de processar
    if (cpfValue && cpfValue.trim() !== "") {
      // Remove a formatação da máscara (deixa apenas números)
      var cpfSemMascara = cpfValue.replace(/\D/g, '');
      cpfField.val(cpfSemMascara);
    }
  });

  $('.coordenada').mask('-999.999999', {
    translation: {
      '9': {
        pattern: /[0-9]/,
        optional: true
      }
    }
  });

  $('.percentual-float').mask('00,00%', { reverse: true });

  var DateTimePickers = function () {
    const _componentDaterange = function () {
      if (!$().daterangepicker) {
        console.warn('Aviso - daterangepicker.js não está carregado.');
        return;
      }

      $('.daterange-single').daterangepicker({
        parentEl: '.content-inner',
        singleDatePicker: true,
        locale: {
          format: "dd/mm/yyyy",
          daysOfWeek: ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'],
          monthNames: ['Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'],
          firstDay: 0 // Domingo como primeiro dia da semana
        }
      });
    }

    return {
      init: function () {
        _componentDaterange();
      }
    }
  }();

  document.addEventListener('DOMContentLoaded', function () {
    DateTimePickers.init();
  });

  $(document).on("change", "[data-preencher-categoria]", function () {
    const categoria = this.form.querySelector("[data-categoria-da-equipe]");
    categoria.value = this.selectedOptions[0]?.dataset.categoriaId || "";
  });

  $(document).on("click", "[data-confirm-delete], [data-confirm-action]", function (event) {
    event.preventDefault();
    const button = event.currentTarget;
    const link = button.dataset.confirmDelete;
    const confirmMessage = button.dataset.confirmAction || button.dataset.confirmMessage ||
      "Arquivar este registro?";

    window.Swal.fire({
      title: 'Tem certeza?',
      text: confirmMessage,
      icon: 'warning',
      showCancelButton: true,
      confirmButtonText: 'Sim, tenho certeza!',
      cancelButtonText: 'Cancelar',
      reverseButtons: true
    }).then((result) => {
      if (result.isConfirmed) {
        if (!link) {
          if (button.form) HTMLFormElement.prototype.submit.call(button.form);
          return;
        }

        // Os links antigos de exclusão podem aparecer fora de um formulário.
        const form = document.createElement("form");
        form.method = "post";
        form.action = link;
        for (const [name, value] of Object.entries({
          _method: "delete",
          authenticity_token: button.dataset.csrfToken
        })) {
          const input = document.createElement("input");
          input.type = "hidden";
          input.name = name;
          input.value = value;
          form.append(input);
        }
        document.body.append(form);
        form.submit();
      }
    });
  });
});
