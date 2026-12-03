
const express = require("express");
const router = express.Router();

const { autenticarToken } = require("../middlewares/auth.middleware");
const perfilController = require("../controller/perfil.controller");

router.get("/", autenticarToken, perfilController.buscarPerfil);

module.exports = router;
