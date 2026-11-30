-- Estrutura do banco usada por Equilibrium/Data/AppDbContext.cs
-- Execute no MySQL Workbench ou com: mysql -u root -p < .sql/01_criar_banco.sql

CREATE DATABASE IF NOT EXISTS sistema_saude_mental
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sistema_saude_mental;

CREATE TABLE IF NOT EXISTS usuarios (
    Id INT NOT NULL AUTO_INCREMENT,
    Nome VARCHAR(100) NOT NULL,
    CPF VARCHAR(14) NULL,
    Email VARCHAR(100) NOT NULL,
    Senha VARCHAR(255) NOT NULL,
    Tipo VARCHAR(20) NOT NULL,
    PRIMARY KEY (Id),
    UNIQUE KEY IX_usuarios_Email (Email),
    UNIQUE KEY IX_usuarios_CPF (CPF)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Heranca TPT: cada tipo de usuario compartilha o Id da tabela usuarios.
CREATE TABLE IF NOT EXISTS pacientes (
    Id INT NOT NULL,
    Idade INT NOT NULL,
    Endereco VARCHAR(200) NOT NULL,
    Telefone VARCHAR(20) NOT NULL,
    PRIMARY KEY (Id),
    CONSTRAINT FK_pacientes_usuarios FOREIGN KEY (Id)
        REFERENCES usuarios (Id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS medicos (
    Id INT NOT NULL,
    CRM VARCHAR(30) NOT NULL,
    Especialidade VARCHAR(100) NOT NULL,
    PRIMARY KEY (Id),
    UNIQUE KEY IX_medicos_CRM (CRM),
    CONSTRAINT FK_medicos_usuarios FOREIGN KEY (Id)
        REFERENCES usuarios (Id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS administradores (
    Id INT NOT NULL,
    NivelAcesso VARCHAR(50) NOT NULL,
    PRIMARY KEY (Id),
    CONSTRAINT FK_administradores_usuarios FOREIGN KEY (Id)
        REFERENCES usuarios (Id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS prontuarios (
    Id INT NOT NULL AUTO_INCREMENT,
    PacienteId INT NOT NULL,
    Observacoes TEXT NOT NULL,
    DataAtendimento DATETIME(6) NOT NULL,
    PRIMARY KEY (Id),
    KEY IX_prontuarios_PacienteId (PacienteId),
    CONSTRAINT FK_prontuarios_pacientes FOREIGN KEY (PacienteId)
        REFERENCES pacientes (Id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS consultas (
    Id INT NOT NULL AUTO_INCREMENT,
    PacienteId INT NOT NULL,
    MedicoId INT NOT NULL,
    DataHora DATETIME(6) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    Observacoes VARCHAR(500) NULL,
    PRIMARY KEY (Id),
    UNIQUE KEY IX_consultas_MedicoId_DataHora (MedicoId, DataHora),
    KEY IX_consultas_PacienteId (PacienteId),
    CONSTRAINT FK_consultas_pacientes FOREIGN KEY (PacienteId)
        REFERENCES pacientes (Id) ON DELETE RESTRICT,
    CONSTRAINT FK_consultas_medicos FOREIGN KEY (MedicoId)
        REFERENCES medicos (Id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Contas ficticias para demonstracao; todas usam a senha Demo123!
-- Senha armazenada como hash ASP.NET Identity PasswordHasher v3 para funcionar no login.
-- Use somente em demonstracoes, nunca com dados reais.
INSERT INTO usuarios (Nome, CPF, Email, Senha, Tipo)
VALUES
('Ana Souza', NULL, 'ana@equilibrium.test', 'AQAAAAIAAYagAAAAEAzDD/jwZjS6KtYjRvFp1VjfyOUcmfMChfva33bG/mIwn0VY6tB7ZKQo2s89FdVCQw==', 'Paciente'),
('Lucas Oliveira', NULL, 'lucas@equilibrium.test', 'AQAAAAIAAYagAAAAEAzDD/jwZjS6KtYjRvFp1VjfyOUcmfMChfva33bG/mIwn0VY6tB7ZKQo2s89FdVCQw==', 'Paciente'),
('Mariana Costa', NULL, 'mariana@equilibrium.test', 'AQAAAAIAAYagAAAAEAzDD/jwZjS6KtYjRvFp1VjfyOUcmfMChfva33bG/mIwn0VY6tB7ZKQo2s89FdVCQw==', 'Medico'),
('Pedro Almeida', NULL, 'pedro@equilibrium.test', 'AQAAAAIAAYagAAAAEAzDD/jwZjS6KtYjRvFp1VjfyOUcmfMChfva33bG/mIwn0VY6tB7ZKQo2s89FdVCQw==', 'Medico'),
('Admin Demonstracao', NULL, 'admin@equilibrium.test', 'AQAAAAIAAYagAAAAEAzDD/jwZjS6KtYjRvFp1VjfyOUcmfMChfva33bG/mIwn0VY6tB7ZKQo2s89FdVCQw==', 'Admin')
ON DUPLICATE KEY UPDATE
    Nome = VALUES(Nome),
    Senha = VALUES(Senha),
    Tipo = VALUES(Tipo);

-- Os IDs sao encontrados pelo e-mail, sem depender de valores fixos.
INSERT IGNORE INTO pacientes (Id, Idade, Endereco, Telefone)
SELECT Id, 28, 'Endereco ficticio para demonstracao', '(48) 90000-0001'
FROM usuarios WHERE Email = 'ana@equilibrium.test' AND Tipo = 'Paciente';

INSERT IGNORE INTO pacientes (Id, Idade, Endereco, Telefone)
SELECT Id, 34, 'Endereco ficticio para demonstracao', '(48) 90000-0002'
FROM usuarios WHERE Email = 'lucas@equilibrium.test' AND Tipo = 'Paciente';

INSERT IGNORE INTO medicos (Id, CRM, Especialidade)
SELECT Id, 'CRM-DEMO-001', 'Psicologia'
FROM usuarios WHERE Email = 'mariana@equilibrium.test' AND Tipo = 'Medico';

INSERT IGNORE INTO medicos (Id, CRM, Especialidade)
SELECT Id, 'CRM-DEMO-002', 'Psiquiatria'
FROM usuarios WHERE Email = 'pedro@equilibrium.test' AND Tipo = 'Medico';

INSERT IGNORE INTO administradores (Id, NivelAcesso)
SELECT Id, 'Total'
FROM usuarios WHERE Email = 'admin@equilibrium.test' AND Tipo = 'Admin';

-- Conteudo ficticio para as telas de demonstracao. A data do registro fica recente.
INSERT INTO prontuarios (PacienteId, Observacoes, DataAtendimento)
SELECT p.Id, 'Registro ficticio para demonstracao.', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 5 DAY), '10:00:00')
FROM pacientes p
JOIN usuarios u ON u.Id = p.Id
WHERE u.Email = 'ana@equilibrium.test'
  AND NOT EXISTS (
      SELECT 1 FROM prontuarios r
      WHERE r.PacienteId = p.Id AND r.Observacoes = 'Registro ficticio para demonstracao.'
  );

-- Consultas em dias futuros, ignoradas se aquele profissional ja estiver ocupado.
INSERT INTO consultas (PacienteId, MedicoId, DataHora, Status, Observacoes)
SELECT p.Id, m.Id, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '14:00:00'), 'Agendada', 'Consulta de demonstracao'
FROM pacientes p
JOIN usuarios pu ON pu.Id = p.Id
JOIN medicos m ON m.CRM = 'CRM-DEMO-001'
JOIN usuarios mu ON mu.Id = m.Id AND mu.Email = 'mariana@equilibrium.test'
WHERE pu.Email = 'ana@equilibrium.test'
  AND NOT EXISTS (
      SELECT 1 FROM consultas c
      WHERE c.MedicoId = m.Id
        AND c.DataHora = TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 2 DAY), '14:00:00')
  );

INSERT INTO consultas (PacienteId, MedicoId, DataHora, Status, Observacoes)
SELECT p.Id, m.Id, TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 3 DAY), '10:00:00'), 'Agendada', 'Consulta de demonstracao'
FROM pacientes p
JOIN usuarios pu ON pu.Id = p.Id
JOIN medicos m ON m.CRM = 'CRM-DEMO-002'
JOIN usuarios mu ON mu.Id = m.Id AND mu.Email = 'pedro@equilibrium.test'
WHERE pu.Email = 'lucas@equilibrium.test'
  AND NOT EXISTS (
      SELECT 1 FROM consultas c
      WHERE c.MedicoId = m.Id
        AND c.DataHora = TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 3 DAY), '10:00:00')
  );

-- Conferencia dos dados carregados.
SELECT Id, Nome, Email, Tipo FROM usuarios ORDER BY Id;
SELECT p.Id, u.Nome, p.Idade FROM pacientes p JOIN usuarios u ON u.Id = p.Id;
SELECT m.Id, u.Nome, m.CRM, m.Especialidade FROM medicos m JOIN usuarios u ON u.Id = m.Id;
SELECT * FROM administradores;
SELECT * FROM consultas ORDER BY DataHora;
