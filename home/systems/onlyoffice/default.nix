{pkgs, ...}: let
  oo = "${pkgs.onlyoffice-desktopeditors}/bin/onlyoffice-desktopeditors --system-title-bar";

  action = name: type: {
    inherit name;
    exec = "${oo} --new:${type}";
  };
in {
  xdg.desktopEntries.onlyoffice-desktopeditors = {
    name = "ONLYOFFICE";
    genericName = "Document Editor";
    comment = "Edit office documents";
    icon = "onlyoffice-desktopeditors";
    exec = "${oo} %U";
    terminal = false;
    categories = ["Office" "WordProcessor" "Spreadsheet" "Presentation"];
    mimeType = [
      "application/msword"
      "application/vnd.ms-excel"
      "application/vnd.ms-powerpoint"
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      "application/vnd.oasis.opendocument.text"
      "application/vnd.oasis.opendocument.spreadsheet"
      "application/vnd.oasis.opendocument.presentation"
      "application/rtf"
      "application/pdf"
      "text/csv"
      "x-scheme-handler/oo-office"
    ];
    settings.StartupWMClass = "ONLYOFFICE";
    actions = {
      NewDocument = action "New document" "word";
      NewSpreadsheet = action "New spreadsheet" "cell";
      NewPresentation = action "New presentation" "slide";
      NewForm = action "New PDF" "form";
    };
  };
}
