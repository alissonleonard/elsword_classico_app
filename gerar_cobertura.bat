@echo off

call flutter test --coverage

echo Executando comandos no WSL...

REM 1. Remove a pasta "view" do relatório de cobertura
wsl lcov --remove /mnt/c/Aplicativos/elsword_classico_app/coverage/lcov.info "*\\view\\*" -o /mnt/c/Aplicativos/elsword_classico_app/coverage/lcov_filtered.info

REM 2. Corrige as barras invertidas no arquivo lcov_filtered.info
wsl sed -i 's/\\/\//g' /mnt/c/Aplicativos/elsword_classico_app/coverage/lcov_filtered.info

REM 3. Gera o relatório HTML
wsl genhtml -o /mnt/c/Aplicativos/elsword_classico_app/coverage/html /mnt/c/Aplicativos/elsword_classico_app/coverage/lcov_filtered.info

REM 4. Abre o arquivo HTML gerado no navegador padrão
start "" "C:\Aplicativos\elsword_classico_app\coverage\html\index.html"

echo Relatorio de cobertura gerado com sucesso!
pause