# Go Garagem - TCC Pós Graduação - Desenvolvimento Web FullStack - PUC Minas

Projeto desenvolvido para a matéria de TCC do Curso de Desenvolvimento Web FullStack da Instituição PUC Minas que consiste
em um sistema que oferece um gerenciamento completo de um estacionamento privado.

---

## Informação de versões:

---

- PHP: 7.4.1 - [Documentação](https://www.php.net/releases/7_4_1.php)
- CODEIGNITER: 3.1.11 - [Documentação](https://codeigniter.com/userguide3/index.html)
- MYSQL - PHPMYADMIN: 5.2.1 - [Documentação](https://www.phpmyadmin.net/docs/)

## Configuração

Os valores do repositório servem para rodar no próprio computador: MySQL em `localhost`, usuário `root` sem senha,
banco `estacionamento` e endereço `http://localhost/estacionamento/`.

Em um servidor, defina a variável de ambiente `CI_ENV=production` e crie estes dois arquivos, que o git ignora:

- `application/config/production/database.php`: cópia de `application/config/database.php` com os dados do servidor.
- `application/config/production/config.php`: `<?php $config['base_url'] = 'https://endereco-do-site/';`

Nunca coloque senhas nos arquivos versionados.
