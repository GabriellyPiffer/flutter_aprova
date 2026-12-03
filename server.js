
require('dotenv').config();

const express = require('express');
const cors = require('cors');

const app = express();

app.use(express.json());
app.use(cors());


app.get('/', (req, res) => {
    res.status(200).json({
        mensagem: 'API Aprov+ funcionando!',
        status: 'online'
    });
});

// IMPORTAÇÃO DAS ROTAS
const flashcardRoutes = require('./src/routes/flashcard.routes');
const materiaRoutes = require('./src/routes/materia.routes');
const simuladoRoutes = require('./src/routes/simulado.routes');
const usuarioRoutes = require('./src/routes/usuario.routes');
const conteudoRoutes = require('./src/routes/conteudo.routes');
const adminRoutes = require('./src/routes/admin.routes');
const questaoRoutes = require('./src/routes/questao.routes');
const alternativaRoutes = require('./src/routes/alternativa.routes');
const flashcardUsuarioRoutes = require('./src/routes/flashcardUsuario.routes');
const respostaRoutes = require('./src/routes/resposta.routes');
const agendaRoutes = require('./src/routes/agenda.routes');
const redacaoRoutes = require('./src/routes/redacao.routes');
const iaRoutes = require('./src/routes/ia.routes');
const redefinirRoutes = require('./src/routes/redefinir.routes');
const perfilRoutes = require('./src/routes/perfil.routes');

// REGISTRO DAS ROTAS
app.use('/agenda', agendaRoutes);
app.use('/flashcards', flashcardRoutes);
app.use('/materia', materiaRoutes);
app.use('/simulado', simuladoRoutes);
app.use('/usuario', usuarioRoutes);
app.use('/conteudo', conteudoRoutes);
app.use('/questao', questaoRoutes);
app.use('/alternativa', alternativaRoutes);
app.use('/flashcardUsuario', flashcardUsuarioRoutes);
app.use('/resposta', respostaRoutes);
app.use('/redacao', redacaoRoutes);
app.use('/ia', iaRoutes);
app.use('/auth', redefinirRoutes);
app.use('/perfil', perfilRoutes);
app.use('/admin', adminRoutes);

// TRATAMENTO DE ROTAS NÃO ENCONTRADAS
app.use((req, res) => {
    res.status(404).json({
        erro: 'Rota não encontrada.'
    });
});

// EXPORTAÇÃO PARA A VERCEL
module.exports = app;

// EXECUÇÃO LOCAL
if (!process.env.VERCEL) {
    const PORT = process.env.PORT || 3000;

    app.listen(PORT, () => {
        console.log(`Servidor rodando na porta ${PORT}`);
    });
}
