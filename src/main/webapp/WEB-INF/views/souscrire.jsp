<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.assurance.model.TypeAssurance, com.assurance.model.Garantie" %>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<TypeAssurance> typesAssurance = (List<TypeAssurance>) request.getAttribute("typesAssurance");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Souscrire un contrat - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <nav class="navbar">
        <a href="<%= ctx %>/dashboard" class="navbar-brand">Portail Assurance</a>
        <div class="nav-links">
            <a href="<%= ctx %>/dashboard" class="nav-link">Tableau de bord</a>
            <a href="<%= ctx %>/client/contrats" class="nav-link active">Mes contrats</a>
            <a href="<%= ctx %>/client/paiements" class="nav-link">Mes paiements</a>
            <a href="<%= ctx %>/logout" class="btn-logout">Se déconnecter</a>
        </div>
    </nav>

    <div class="container">
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Souscrire un nouveau contrat</h1>
                    <p class="page-subtitle">Sélectionnez une formule d'assurance adaptée à vos besoins</p>
                </div>
                <a href="<%= ctx %>/client/contrats" class="btn-action btn-action-secondary">
                    Retour à mes contrats
                </a>
            </div>

            <% if (request.getAttribute("errorMessage") != null) { %>
                <div class="alert-error">
                    <%= request.getAttribute("errorMessage") %>
                </div>
            <% } %>

            <% if (typesAssurance == null || typesAssurance.isEmpty()) { %>
                <div class="alert-error">
                    Aucune formule d'assurance n'est actuellement disponible au catalogue.
                </div>
            <% } else { %>
                <form action="<%= ctx %>/client/souscrire" method="post">
                    <h2 class="section-title">1. Choisissez votre formule d'assurance</h2>
                    <div class="offers-grid">
                        <% for (int i = 0; i < typesAssurance.size(); i++) {
                            TypeAssurance t = typesAssurance.get(i);
                        %>
                            <label class="offer-card">
                                <div>
                                    <div class="offer-header">
                                        <input type="radio" name="typeAssuranceId" value="<%= t.getId() %>" <%= (i == 0) ? "checked" : "" %> required>
                                        <span><%= t.getNom() %></span>
                                    </div>
                                    <div class="offer-price">
                                        <%= String.format("%.2f € / an", t.getPrixDeBase()) %>
                                    </div>
                                    <p class="offer-desc">
                                        <%= (t.getDescription() != null) ? t.getDescription() : "" %>
                                    </p>

                                    <% if (t.getGaranties() != null && !t.getGaranties().isEmpty()) { %>
                                        <ul class="garanties-list">
                                            <% for (Garantie g : t.getGaranties()) { %>
                                                <li><%= g.getNom() %></li>
                                            <% } %>
                                        </ul>
                                    <% } %>
                                </div>
                            </label>
                        <% } %>
                    </div>

                    <h2 class="section-title">2. Durée d'engagement</h2>
                    <div class="form-group">
                        <label for="dureeMois">Durée initiale du contrat</label>
                        <select id="dureeMois" name="dureeMois" class="form-control">
                            <option value="12" selected>1 an (12 mois)</option>
                            <option value="24">2 ans (24 mois)</option>
                            <option value="36">3 ans (36 mois)</option>
                        </select>
                    </div>

                    <div class="action-links">
                        <button type="submit" class="btn-action">Valider la souscription</button>
                        <a href="<%= ctx %>/client/contrats" class="btn-action btn-action-secondary">Annuler</a>
                    </div>
                </form>
            <% } %>
        </div>
    </div>

</body>
</html>