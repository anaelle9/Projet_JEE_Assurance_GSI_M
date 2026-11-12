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
    <style>
        .offers-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 16px;
            margin: 16px 0 24px;
        }
        .offer-card {
            border: 2px solid #e5e7eb;
            border-radius: 10px;
            padding: 18px;
            cursor: pointer;
            transition: border-color 0.2s, background-color 0.2s;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .offer-card:hover {
            border-color: #93c5fd;
        }
        .offer-card input[type="radio"] {
            margin-right: 8px;
        }
        .offer-price {
            font-size: 20px;
            font-weight: 700;
            color: #2563eb;
            margin: 10px 0;
        }
        .garanties-list {
            margin-top: 10px;
            padding-left: 18px;
            font-size: 13px;
            color: #4b5563;
        }
        .garanties-list li {
            margin-bottom: 4px;
        }
    </style>
</head>
<body>

    <nav class="navbar">
        <a href="<%= ctx %>/dashboard" class="navbar-brand">Portail Assurance</a>
        <div class="nav-links">
            <a href="<%= ctx %>/dashboard">Tableau de bord</a>
            <a href="<%= ctx %>/client/contrats">Mes contrats</a>
            <a href="<%= ctx %>/client/paiements">Mes paiements</a>
            <a href="<%= ctx %>/logout" class="btn-logout">Se déconnecter</a>
        </div>
    </nav>

    <div class="container">
        <div class="card">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
                <h2 style="margin-bottom: 0;">Souscrire un nouveau contrat</h2>
                <a href="<%= ctx %>/client/contrats" class="btn-secondary">Retour à mes contrats</a>
            </div>

            <% if (request.getAttribute("errorMessage") != null) { %>
                <div class="alert alert-error">
                    <%= request.getAttribute("errorMessage") %>
                </div>
            <% } %>

            <% if (typesAssurance == null || typesAssurance.isEmpty()) { %>
                <div class="alert alert-error">
                    Aucune formule d'assurance n'est actuellement disponible au catalogue.
                </div>
            <% } else { %>
                <form action="<%= ctx %>/client/souscrire" method="post">
                    <h3>1. Choisissez votre formule d'assurance</h3>
                    <div class="offers-grid">
                        <% for (int i = 0; i < typesAssurance.size(); i++) {
                            TypeAssurance t = typesAssurance.get(i);
                        %>
                            <label class="offer-card">
                                <div>
                                    <div style="font-weight: 700; font-size: 16px;">
                                        <input type="radio" name="typeAssuranceId" value="<%= t.getId() %>" <%= (i == 0) ? "checked" : "" %> required>
                                        <%= t.getNom() %>
                                    </div>
                                    <div class="offer-price">
                                        <%= String.format("%.2f € / an", t.getPrixDeBase()) %>
                                    </div>
                                    <p class="muted" style="font-size: 13px;">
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

                    <h3>2. Durée d'engagement</h3>
                    <div class="form-row" style="margin-bottom: 24px;">
                        <div class="form-group" style="max-width: 300px;">
                            <label for="dureeMois">Durée initiale du contrat</label>
                            <select id="dureeMois" name="dureeMois" class="form-control">
                                <option value="12" selected>1 an (12 mois)</option>
                                <option value="24">2 ans (24 mois)</option>
                                <option value="36">3 ans (36 mois)</option>
                            </select>
                        </div>
                    </div>

                    <div class="actions">
                        <button type="submit" class="btn-primary">Valider la souscription</button>
                        <a href="<%= ctx %>/client/contrats" class="btn-secondary">Annuler</a>
                    </div>
                </form>
            <% } %>
        </div>
    </div>

</body>
</html>