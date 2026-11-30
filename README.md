# Equilibrium

Sistema web de demonstracao para agendamento de consultas e gerenciamento de pacientes e profissionais.

## Como preparar em outro computador

1. Baixe o projeto

Baixe ou clone este repositorio no computador. Os comandos abaixo devem ser executados na pasta principal do projeto, onde esta este README.

2. Instale o que o projeto precisa

No Windows, abra o PowerShell e instale o SDK do .NET 10:

```powershell
winget install --id Microsoft.DotNet.SDK.10 --exact
```

O .NET SDK e o MySQL Server sao necessarios. Instale o MySQL Server pelo instalador utilizado no seu computador. O Workbench serve para abrir e executar o script do banco.

O comando usado para adicionar o conector MySQL ao projeto foi este:

```powershell
cd Equilibrium
dotnet add package MySql.EntityFrameworkCore
```

O pacote ja esta listado no arquivo `Equilibrium/Equilibrium.csproj`, entao nao precisa rodar esse comando novamente ao baixar o projeto.

3. Crie o banco com os dados de exemplo

1. Inicie o MySQL Server.
2. Abra o MySQL Workbench e conecte ao servidor local.
3. Abra o arquivo `.sql/01_criar_banco.sql`.
4. Execute o script. Ele cria as tabelas e adiciona pacientes, profissionais e consultas ficticios. O administrador de desenvolvimento e configurado separadamente pela aplicacao.

As contas de exemplo usam a senha `Demo123!`. Por exemplo, entre com `ana@equilibrium.test` para acessar como paciente.

4. Configure a conexao com o MySQL

Abra `Equilibrium/appsettings.Development.json` e ajuste `ConnectionStrings:ConexaoMySQL` para o usuario e a senha configurados no seu MySQL. O valor `Server=localhost` indica que o banco esta neste mesmo computador.

5. Inicie o sistema

Abra um terminal na pasta principal do projeto e execute:

```powershell
cd Equilibrium
dotnet run
```

Abra no navegador o endereco local que aparecer no terminal, normalmente comecando por `http://localhost:` ou `https://localhost:`.

## Observacoes

- Cada computador que for executar o sistema precisa ter o .NET 10 SDK e acesso a um servidor MySQL.
- Para usar um unico banco em varios computadores, o MySQL deve ficar em um computador servidor e a conexao deve usar o endereco desse servidor no lugar de `localhost`.
- As contas e consultas do script sao ficticias e servem apenas para demonstracao.
