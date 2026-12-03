
const prisma = require("../data/prisma");

const buscarPerfil = async (req, res) => {
    try {
        const usuarioId = Number(req.usuario.id);

        if (!Number.isInteger(usuarioId) || usuarioId <= 0) {
            return res.status(401).json({
                erro: "Usuário não autenticado."
            });
        }

        const usuario = await prisma.usuario.findUnique({
            where: {
                id: usuarioId
            },
            select: {
                id: true,
                nome: true,
                email: true,
                dataCadastro: true
            }
        });

        if (!usuario) {
            return res.status(404).json({
                erro: "Usuário não encontrado."
            });
        }

        const filtroRespostas = {
            simulado: {
                is: {
                    usuarioId
                }
            }
        };

        const [
            totalRespostas,
            respostasCorretas,
            questoesRespondidas,
            totalQuestoes
        ] = await Promise.all([
            prisma.resposta.count({
                where: filtroRespostas
            }),

            prisma.resposta.count({
                where: {
                    ...filtroRespostas,
                    correta: true
                }
            }),

            prisma.resposta.findMany({
                where: filtroRespostas,
                select: {
                    questaoId: true
                },
                distinct: ["questaoId"]
            }),

            prisma.questao.count()
        ]);

        const taxaAcertos = totalRespostas > 0
            ? Math.round((respostasCorretas / totalRespostas) * 100)
            : 0;

        const progresso = totalQuestoes > 0
            ? Math.round((questoesRespondidas.length / totalQuestoes) * 100)
            : 0;

        return res.status(200).json({
            ...usuario,
            questoesResolvidas: totalRespostas,
            taxaAcertos,
            tempoEstudo: null,
            progresso
        });

    } catch (erro) {
        console.error("ERRO AO BUSCAR PERFIL:", erro);

        return res.status(500).json({
            erro: "Erro interno no servidor ao buscar perfil."
        });
    }
};

module.exports = {
    buscarPerfil
};
