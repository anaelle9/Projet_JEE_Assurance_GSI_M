<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inscription - Portail Assurance</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body class="login-body">

    <div class="login-card">
        <div class="login-header">
            <h2>Créer un compte</h2>
            <p>Inscription espace client</p>
        </div>

        <% if (request.getAttribute("errorMessage") != null) { %>
            <div class="alert alert-error">
                ${errorMessage}
            </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <div class="form-group">
                <label for="nom">Nom</label>
                <input type="text" id="nom" name="nom" class="form-control" value="${nom}" required>
            </div>

            <div class="form-group">
                <label for="prenom">Prénom</label>
                <input type="text" id="prenom" name="prenom" class="form-control" value="${prenom}" required>
            </div>

            <div class="form-group">
                <label for="email">Adresse email</label>
                <input type="email" id="email" name="email" class="form-control" value="${email}" placeholder="nom@exemple.com" required>
            </div>

            <div class="form-group">
                <label for="telephone">Numéro de téléphone (10 chiffres)</label>
                <input type="text" id="telephone" name="telephone" class="form-control"
                       value="${telephone}" placeholder="0601020304"
                       maxlength="10" pattern="0[0-9]{9}"
                       title="Le numéro de téléphone doit contenir exactement 10 chiffres (ex: 0601020304)" required>
            </div>

            <div class="form-group">
                <label for="adresse">Adresse postale</label>
                <input type="text" id="adresse" name="adresse" class="form-control"
                       value="${adresse}" placeholder="1 rue de Paris, 75001 Paris" required>
            </div>

            <div class="form-group">
                <label for="numeroSecuriteSociale">Numéro de sécurité sociale (13 à 15 chiffres)</label>
                <input type="text" id="numeroSecuriteSociale" name="numeroSecuriteSociale" class="form-control"
                       value="${numeroSecuriteSociale}" placeholder="1800175000001"
                       maxlength="15" pattern="[0-9]{13,15}"
                       title="Le numéro de sécurité sociale doit contenir entre 13 et 15 chiffres" required>
            </div>

            <div class="form-group">
                <label for="motDePasse">Mot de passe</label>
                <input type="password" id="motDePasse" name="motDePasse" class="form-control" placeholder="••••••••" required>
            </div>

            <button type="submit" class="btn-submit">S'inscrire</button>
        </form>

        <p style="text-align: center; margin-top: 15px;">
            Déjà un compte ? <a href="${pageContext.request.contextPath}/login">Se connecter</a>
        </p>
    </div>

</body>
</html>