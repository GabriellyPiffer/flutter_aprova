
const prisma = require("../data/prisma");
const jwt = require("jsonwebtoken");
const bcrypt = require("bcrypt");
const crypto = require("crypto");
const { OAuth2Client } = require("google-auth-library");

const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

// GERAR JWT
const gerarToken = (usuario) => {
    if (!process.env.JWT_SECRET) {
        throw new Error("JWT_SECRET não configurado no .env");
    }

    return jwt.sign(
        {
            id: usuario.id,
            email: usuario.email,
            tipo: usuario.tipo
        },
        process.env.JWT_SECRET,
        { expiresIn: "8h" }
    );
};

// CADASTRAR USUÁRIO
const adicionar = async (req, res) => {
    try {
        const { nome, email, senha, tipo } = req.body;

        if (!nome || !email || !senha) {
            return res.status(400).json({
                erro: "Os campos nome, email e senha são obrigatórios."
            });
        }

        const emailNormalizado = email.trim().toLowerCase();

        const usuarioExiste = await prisma.usuario.findUnique({
            where: { email: emailNormalizado }
        });

        if (usuarioExiste) {
            return res.status(400).json({
                erro: "Já existe um usuário cadastrado com este e-mail."
            });
        }

        const senhaHash = await bcrypt.hash(senha, 10);

        const novoUsuario = await prisma.usuario.create({
            data: {
                nome,
                email: emailNormalizado,
                senha: senhaHash,
                tipo: tipo ? tipo.toUpperCase() : "ALUNO"
            },
            select: {
                id: true,
                nome: true,
                email: true,
                tipo: true,
                dataCadastro: true
            }
        });

        return res.status(201).json({
            mensagem: "Usuário cadastrado com sucesso!",
            usuario: novoUsuario
        });

    } catch (erro) {
        console.error("Erro detalhado no cadastro:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao cadastrar usuário."
        });
    }
};

// LOGIN TRADICIONAL
const login = async (req, res) => {
    try {
        const { email, senha } = req.body;

        if (!email || !senha) {
            return res.status(400).json({
                erro: "E-mail e senha são obrigatórios."
            });
        }

        const emailNormalizado = email.trim().toLowerCase();

        const usuario = await prisma.usuario.findUnique({
            where: { email: emailNormalizado }
        });

        if (!usuario) {
            return res.status(401).json({
                erro: "E-mail ou senha incorretos."
            });
        }

        const senhaValida = await bcrypt.compare(
            senha,
            usuario.senha
        );

        if (!senhaValida) {
            return res.status(401).json({
                erro: "E-mail ou senha incorretos."
            });
        }

        const dadosUsuario = {
            id: usuario.id,
            nome: usuario.nome,
            email: usuario.email,
            tipo: usuario.tipo,
            dataCadastro: usuario.dataCadastro
        };

        const token = gerarToken(usuario);

        return res.status(200).json({
            mensagem: "Login realizado com sucesso!",
            usuario: dadosUsuario,
            token
        });

    } catch (erro) {
        console.error("Erro ao realizar login:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao realizar login."
        });
    }
};

// LOGIN COM GOOGLE
const loginGoogle = async (req, res) => {
    try {
        const { credential } = req.body;

        if (!credential) {
            return res.status(400).json({
                erro: "Token do Google não informado."
            });
        }

        if (!process.env.GOOGLE_CLIENT_ID) {
            console.error("GOOGLE_CLIENT_ID não configurado.");

            return res.status(500).json({
                erro: "Autenticação Google não configurada no servidor."
            });
        }

        // VALIDAR TOKEN DO GOOGLE
        const ticket = await googleClient.verifyIdToken({
            idToken: credential,
            audience: process.env.GOOGLE_CLIENT_ID
        });

        const dadosGoogle = ticket.getPayload();

        if (
            !dadosGoogle ||
            !dadosGoogle.email ||
            dadosGoogle.email_verified !== true
        ) {
            return res.status(401).json({
                erro: "Não foi possível validar sua conta Google."
            });
        }

        const email = dadosGoogle.email.trim().toLowerCase();
        const nome = dadosGoogle.name || email.split("@")[0];

        // PROCURAR USUÁRIO NO BANCO
        let usuario = await prisma.usuario.findUnique({
            where: { email }
        });

        // CADASTRAR AUTOMATICAMENTE NO PRIMEIRO ACESSO
        if (!usuario) {
            const senhaAleatoria = crypto
                .randomBytes(32)
                .toString("hex");

            const senhaHash = await bcrypt.hash(
                senhaAleatoria,
                10
            );

            try {
                usuario = await prisma.usuario.create({
                    data: {
                        nome,
                        email,
                        senha: senhaHash,
                        tipo: "ALUNO"
                    }
                });

            } catch (erroCadastro) {
                // Evita erro caso dois primeiros acessos
                // aconteçam simultaneamente.
                if (erroCadastro.code !== "P2002") {
                    throw erroCadastro;
                }

                usuario = await prisma.usuario.findUnique({
                    where: { email }
                });

                if (!usuario) {
                    throw erroCadastro;
                }
            }
        }

        // GERAR O MESMO JWT DO LOGIN TRADICIONAL
        const token = gerarToken(usuario);

        const dadosUsuario = {
            id: usuario.id,
            nome: usuario.nome,
            email: usuario.email,
            tipo: usuario.tipo,
            dataCadastro: usuario.dataCadastro
        };

        return res.status(200).json({
            mensagem: "Login com Google realizado com sucesso!",
            usuario: dadosUsuario,
            token
        });

    } catch (erro) {
        console.error("Erro no login com Google:", erro);

        if (
            erro.name === "Error" &&
            (
                erro.message.includes("Wrong number of segments") ||
                erro.message.includes("Token used too late") ||
                erro.message.includes("Invalid token") ||
                erro.message.includes("Wrong recipient")
            )
        ) {
            return res.status(401).json({
                erro: "Token do Google inválido ou expirado."
            });
        }

        if (
            erro.message &&
            erro.message.includes("JWT_SECRET")
        ) {
            return res.status(500).json({
                erro: "Configuração de autenticação do servidor inválida."
            });
        }

        return res.status(401).json({
            erro: "Não foi possível realizar o login com Google."
        });
    }
};

// LISTAR USUÁRIOS
const listar = async (req, res) => {
    try {
        const usuarios = await prisma.usuario.findMany({
            select: {
                id: true,
                nome: true,
                email: true,
                tipo: true,
                dataCadastro: true
            }
        });

        return res.status(200).json(usuarios);

    } catch (erro) {
        console.error("Erro ao listar usuários:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao listar usuários."
        });
    }
};

// BUSCAR USUÁRIO
const buscar = async (req, res) => {
    try {
        const { id } = req.params;

        if (isNaN(Number(id))) {
            return res.status(400).json({
                erro: "ID de usuário inválido."
            });
        }

        const usuario = await prisma.usuario.findUnique({
            where: { id: Number(id) },
            select: {
                id: true,
                nome: true,
                email: true,
                tipo: true,
                dataCadastro: true
            }
        });

        if (!usuario) {
            return res.status(404).json({
                erro: "Usuário não encontrado."
            });
        }

        return res.status(200).json(usuario);

    } catch (erro) {
        console.error("Erro ao buscar usuário:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao buscar usuário."
        });
    }
};

// ATUALIZAR USUÁRIO
const atualizar = async (req, res) => {
    try {
        const { id } = req.params;
        const { nome, email, senha, tipo } = req.body;

        if (isNaN(Number(id))) {
            return res.status(400).json({
                erro: "ID de usuário inválido."
            });
        }

        const usuarioExiste = await prisma.usuario.findUnique({
            where: { id: Number(id) }
        });

        if (!usuarioExiste) {
            return res.status(404).json({
                erro: "Usuário não encontrado."
            });
        }

        const dadosAtualizacao = {};

        if (nome) dadosAtualizacao.nome = nome;

        if (email) {
            dadosAtualizacao.email = email.trim().toLowerCase();
        }

        if (senha) {
            dadosAtualizacao.senha = await bcrypt.hash(senha, 10);
        }

        if (tipo) {
            dadosAtualizacao.tipo = tipo.toUpperCase();
        }

        const usuarioAtualizado = await prisma.usuario.update({
            where: { id: Number(id) },
            data: dadosAtualizacao,
            select: {
                id: true,
                nome: true,
                email: true,
                tipo: true,
                dataCadastro: true
            }
        });

        return res.status(200).json({
            mensagem: "Usuário atualizado com sucesso!",
            usuario: usuarioAtualizado
        });

    } catch (erro) {
        console.error("Erro ao atualizar usuário:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao atualizar usuário."
        });
    }
};

// EXCLUIR USUÁRIO
const excluir = async (req, res) => {
    try {
        const { id } = req.params;

        if (isNaN(Number(id))) {
            return res.status(400).json({
                erro: "ID de usuário inválido."
            });
        }

        const usuarioExiste = await prisma.usuario.findUnique({
            where: { id: Number(id) }
        });

        if (!usuarioExiste) {
            return res.status(404).json({
                erro: "Usuário não encontrado."
            });
        }

        await prisma.usuario.delete({
            where: { id: Number(id) }
        });

        return res.status(200).json({
            mensagem: "Usuário removido com sucesso!"
        });

    } catch (erro) {
        console.error("Erro ao excluir usuário:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao excluir usuário."
        });
    }
};

module.exports = {
    adicionar,
    login,
    loginGoogle,
    listar,
    buscar,
    atualizar,
    excluir
};
