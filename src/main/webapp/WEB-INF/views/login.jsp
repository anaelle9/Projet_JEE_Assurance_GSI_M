<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion - Portail Assurance</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="login-body">

    <div class="login-card">
        <div class="login-header">
            <h2>Espace Assurance</h2>
            <p>Connectez-vous à votre compte</p>
        </div>

        <% if (request.getAttribute("errorMessage") != null) { %>
            <div class="alert alert-error">
                ${errorMessage}
            </div>
        <% } %>

        <% if ("success".equals(request.getParameter("logout"))) { %>
            <div class="alert alert-success">
                Vous avez bien été déconnecté.
            </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label for="email">Adresse email</label>
                <input type="email" id="email" name="email" class="form-control" 
                       value="${emailEntered}" placeholder="nom@exemple.com" required autocomplete="username">
            </div>

            <div class="form-group">
                <label for="motDePasse">Mot de passe</label>
                <input type="password" id="motDePasse" name="motDePasse" class="form-control" 
                       placeholder="••••••••" required autocomplete="current-password">
            </div>

            <button type="submit" class="btn-submit">Se connecter</button>
        </form>
        <p style="text-align: center; margin-top: 15px;">
            Pas encore de compte ? <a href="${pageContext.request.contextPath}/register">Créer un compte client</a>
        </p>
    </div>

</body>
</html>