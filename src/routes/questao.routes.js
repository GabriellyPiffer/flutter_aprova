
const express = require("express");
const router = express.Router();

const {
    autenticarToken
} = require("../middlewares/auth.middleware");

const {
    adicionar,
    listar,
    buscar,
    atualizar,
    excluir,
    registrarResposta,
    listarMinhasRespostas
} = require("../controller/questao.controller");

// QUESTÕES
router.post("/adicionar", adicionar);
router.get("/listar", listar);
router.get("/buscar/:id", buscar);
router.put("/atualizar/:id", atualizar);
router.delete("/excluir/:id", excluir);

// RESPOSTAS DO BANCO DE QUESTÕES
router.post("/responder", autenticarToken, registrarResposta);
router.get("/minhas-respostas", autenticarToken, listarMinhasRespostas);

module.exports = router;
