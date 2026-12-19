# Robocopy.bat 2.0

Migração interativa de arquivos Windows. Execute o BAT com dois cliques; utiliza Robocopy e Windows PowerShell nativos.

## Procedimento seguro

1. Use uma conta autorizada com senha forte. Prefira permissões mínimas necessárias; para perfis de terceiros, use uma conta administrativa autorizada e execute como administrador quando necessário.
2. No destino, conceda acesso somente à conta escolhida, tanto no compartilhamento quanto no NTFS. Mantenha compartilhamento protegido por senha, firewall e assinatura SMB ativos. Prefira SMB 3 com criptografia para dados sensíveis e rede dedicada.
3. Autentique previamente no mesmo contexto de execução, por exemplo: `net use \\PCDESTINO\Nova /user:PCDESTINO\Administrador *`. O asterisco solicita a senha sem gravá-la no comando. Prefira nome do computador confiável; IP em rede isolada pode ser necessário.
4. Informe origem e destino absolutos, confirme com S e confira o relatório. O script verifica acesso de escrita criando e removendo um arquivo temporário.
5. Confira os dados antes de apagar a origem. Encerre a conexão específica com `net use \\PCDESTINO\Nova /delete`, remova compartilhamentos temporários e restaure permissões e IP.
6. Se excepcionalmente o compartilhamento protegido por senha tiver sido desativado, reative-o imediatamente ao terminar ou cancelar. Restaure também quaisquer políticas SMB e firewall alteradas. Não recomendamos acesso convidado nem desativação dessas proteções.

## Recursos e limites

32 threads, /E /Z /R:2 /W:2 /XJ /COPY:DAT /DCOPY:DAT, exclusão de $RECYCLE.BIN, ETA por arquivo, logs em %LOCALAPPDATA%\RobocopyLogs. Sem /MIR ou exclusão de extras. Arquivos modificados podem ser sobrescritos. Código >= 8 indica falhas; códigos inferiores podem indicar divergências. Proteja os logs.

Validação de caminhos iguais ou sobrepostos por nome e pontos de reanálise nos ancestrais acessíveis. Não detecta todos os aliases de rede, unidades mapeadas ou mudanças concorrentes. Não use destinos que apontem para a origem por outro nome. Administrador não garante acesso a arquivos bloqueados, EFS ou todas as ACLs. Não há restauração completa de perfil nem percentual global. O script não altera políticas de segurança automaticamente.

## Testes

A aba Actions registra testes automatizados em Windows quando o workflow estiver disponível e executado. Crossover físico, autenticação entre PCs, arquivos corrompidos e interrupção real exigem validação manual. Não considere testes aprovados sem resultado verde.

## Referências

- https://learn.microsoft.com/pt-br/windows-server/administration/windows-commands/robocopy
- https://learn.microsoft.com/windows-server/storage/file-server/smb-signing
- https://learn.microsoft.com/troubleshoot/windows-server/networking/guest-access-in-smb2-is-disabled-by-default
