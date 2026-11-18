<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.assurance.model.Utilisateur, com.assurance.model.Role" %>
<%
    Utilisateur u = (Utilisateur) session.getAttribute("currentUser");
    Role role = (u != null) ? u.getRole() : null;
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tableau de bord - Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <nav class="navbar">
        <div class="navbar-brand">
            Portail Assurance
        </div>
        <a href="<%= ctx %>/logout" class="btn-logout">
            Se déconnecter
        </a>
    </nav>

    <div class="container">
        <div class="profile-card">
            <h1 class="welcome-title">Bienvenue, <%= (u != null) ? (u.getPrenom() + " " + u.getNom()) : "" %></h1>
            <p class="welcome-subtitle">Espace personnel et gestion de session active</p>

            <div class="info-grid">
                <div class="info-item">
                    <div class="info-label">Identifiant / Rôle</div>
                    <div class="info-value">
                        <span class="role-badge"><%= (role != null) ? role.name() : "-" %></span>
                    </div>
                </div>

                <div class="info-item">
                    <div class="info-label">Adresse email</div>
                    <div class="info-value"><%= (u != null) ? u.getEmail() : "" %></div>
                </div>
            </div>
        </div>

        <div class="actions-card">
            <h2 class="actions-title">Services disponibles</h2>
            <div class="action-links">
                
                <% if (role == Role.CLIENT) { %>
                    <a href="<%= ctx %>/client/paiements" class="btn-action">
                        Mes paiements &amp; quittances
                    </a>
                    <a href="<%= ctx %>/client/contrats" class="btn-action btn-action-secondary">
                        Mes contrats
                    </a>
                <% } %>

                <% if (role == Role.AGENT) { %>
                    <a href="<%= ctx %>/agent/remboursements" class="btn-action">
                        Gestion des remboursements
                    </a>
                    <a href="<%= ctx %>/agent/sinistres" class="btn-action btn-action-secondary">
                        Gestion des sinistres
                    </a>
                <% } %>

                <% if (role == Role.ADMIN) { %>
                    <a href="<%= ctx %>/admin/utilisateurs" class="btn-action">
                        Administration des utilisateurs
                    </a>
                    <a href="<%= ctx %>/agent/remboursements" class="btn-action btn-action-secondary">
                        Accès remboursements
                    </a>
                    <a href="<%= ctx %>/agent/sinistres" class="btn-action btn-action-secondary">
                        Accès sinistres
                    </a>
                <% } %>

            </div>
        </div>
    </div>

</body>
</html>