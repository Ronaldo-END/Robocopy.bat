# Robocopy.bat

Ferramenta interativa para transferência massiva de arquivos e backup de perfis Windows, utilizando o Robocopy nativo.

## Como usar

1. Baixe `Robocopy.bat` e execute com dois cliques.
2. Informe a pasta de origem e a pasta de destino (local ou SMB).
3. Confirme com `S`.
4. Confira o resumo e o relatório ao terminar.

Exemplo: origem `C:\Users\Usuario`, destino `\\192.168.1.2\Nova\Usuario`.

## Recursos

- 32 threads, cópia reiniciável, duas novas tentativas com intervalo de dois segundos.
- Inclui arquivos ocultos e AppData; ignora junctions e `$RECYCLE.BIN`.
- Preserva dados, atributos e datas; ignora arquivos iguais e atualiza arquivos modificados.
- Não utiliza `/MIR` nem apaga arquivos extras do destino.
- Exibe ETA por arquivo e salva relatórios em `%LOCALAPPDATA%\RobocopyLogs`.
- Código de retorno igual ou superior a 8 indica falhas de cópia.

## Cuidados

O compartilhamento SMB deve estar acessível e autenticado previamente. Use permissões adequadas. Arquivos bloqueados ou corrompidos podem falhar. Não use um destino dentro da origem. A cópia do perfil não garante a recuperação de credenciais nem substitui uma migração completa do Windows. Confira os dados antes de apagar a origem. Não há porcentagem global de progresso.

A versão BAT ainda não foi testada em Windows real.
