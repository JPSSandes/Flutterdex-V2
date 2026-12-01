# O QUE É A FLUTTERDEX V2?

A Flutterdex é um mock-up de uma pokédex feito utilizando os recursos
da linguagem Dart juntamente do framework Flutter para desenvolvimento
mobile híbrido. Esta é a versão 2 do projeto, com a principal diferença 
sendo a adição de um back end em C# enquanto utiliza recursos Docker.
Para mais informações, é possível acessar o projeto original ao clicar
no seguinte link: https://github.com/JPSSandes/Flutterdex

## COMO EXECUTAR

### Requisitos

Docker com Docker Compose
Flutter SDK
Um emulador Android (ou o app como janela de desktop Linux)

### 1. Back-end (API e banco)

Na raiz do repositório:

`docker compose up -d --build`

Na primeira vez, o build baixa as imagens do .NET e do PostgreSQL e pode demorar alguns minutos. Para conferir:

`docker compose ps
curl "http://localhost:5000/api/pokemons?pagina=1&tamanho=3"`

Para parar:

`docker compose down       # mantém os dados do banco
docker compose down -v    # apaga também os dados (a API os recarrega ao subir de novo)`

### 2. Front-end (app Flutter)

`cd frontend
flutter pub get
flutter run`

Emulador Android: o app acessa a API em http://10.0.2.2:5000 (endereço do computador visto de dentro do emulador).
Desktop Linux (flutter run -d linux): o app acessa http://localhost:5000.
O endereço é escolhido automaticamente em frontend/lib/services/api_config.dart.

### Login (dados fictícios)

Usuário: ash
Senha: pikachu123

Sem login, o app permite consultar a lista e os detalhes. Logado, é possível favoritar pokémons, filtrar só os favoritos e alternar entre tema claro e escuro.

## DEPENDÊNCIAS

Flutter: provider (estado do app e navegação) e http (comunicação com a API).
C#: Npgsql.EntityFrameworkCore.PostgreSQL (acesso ao PostgreSQL com o Entity Framework Core).