<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.assurance.model.Utilisateur, com.assurance.model.Client, com.assurance.model.Role" %>
<%
    Utilisateur u = (Utilisateur) session.getAttribute("currentUser");
    Role role = (u != null) ? u.getRole() : null;
    Client client = (u instanceof Client) ? (Client) u : null;
    String ctx = request.getContextPath();
    boolean hasError = request.getAttribute("errorMessage") != null;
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

    <% if (role == Role.ADMIN) { %>
	    <jsp:include page="/WEB-INF/views/includes/navbar-admin.jsp"><jsp:param name="activePage" value="dashboard"/></jsp:include>
	<% } else if (role == Role.AGENT) { %>
	    <jsp:include page="/WEB-INF/views/includes/navbar-agent.jsp"><jsp:param name="activePage" value="dashboard"/></jsp:include>
	<% } else { %>
	    <jsp:include page="/WEB-INF/views/includes/navbar-client.jsp"><jsp:param name="activePage" value="dashboard"/></jsp:include>
	<% } %>

    <div class="container">
        <div class="profile-card">
            <h1 class="welcome-title">Bienvenue, <%= (u != null) ? (u.getPrenom() + " " + u.getNom()) : "" %></h1>
            <p class="welcome-subtitle">Espace personnel et gestion de session active</p>

            <% if (request.getAttribute("successMessage") != null) { %>
                <div class="alert alert-success">${successMessage}</div>
            <% } %>
            <% if (hasError) { %>
                <div class="alert alert-error">${errorMessage}</div>
            <% } %>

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

                <% if (client != null) { %>
                    <div class="info-item">
                        <div class="info-label">Numéro de téléphone</div>
                        <div class="info-value"><%= (client.getTelephone() != null && !client.getTelephone().isEmpty()) ? client.getTelephone() : "-" %></div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">Adresse postale</div>
                        <div class="info-value"><%= (client.getAdresse() != null && !client.getAdresse().isEmpty()) ? client.getAdresse() : "-" %></div>
                    </div>

                    <div class="info-item">
                        <div class="info-label">N° Sécurité Sociale</div>
                        <div class="info-value"><%= (client.getNumeroSecuriteSociale() != null && !client.getNumeroSecuriteSociale().isEmpty()) ? client.getNumeroSecuriteSociale() : "-" %></div>
                    </div>
                <% } %>
            </div>

            <div style="margin-top: 20px;">
                <button type="button" id="btnToggleEdit" class="btn-action btn-action-secondary" onclick="toggleEditForm()">
                    Modifier mes informations
                </button>
            </div>

            <form id="editProfileForm" action="<%= ctx %>/dashboard" method="post"
                  style="display: <%= hasError ? "block" : "none" %>; margin-top: 20px; border-top: 1px solid #e2e8f0; padding-top: 20px;">
                <h3>Modifier mes informations personnelles</h3>

                <div class="form-group">
                    <label for="nom">Nom</label>
                    <input type="text" id="nom" name="nom" class="form-control" value="<%= (u != null) ? u.getNom() : "" %>" required>
                </div>

                <div class="form-group">
                    <label for="prenom">Prénom</label>
                    <input type="text" id="prenom" name="prenom" class="form-control" value="<%= (u != null) ? u.getPrenom() : "" %>" required>
                </div>

                <div class="form-group">
                    <label for="email">Adresse email</label>
                    <input type="email" id="email" name="email" class="form-control" value="<%= (u != null) ? u.getEmail() : "" %>" required>
                </div>

                <% if (client != null) { %>
                    <div class="form-group">
                        <label for="telephone">Numéro de téléphone (10 chiffres)</label>
                        <input type="text" id="telephone" name="telephone" class="form-control"
                               value="<%= (client.getTelephone() != null) ? client.getTelephone() : "" %>"
                               maxlength="10" pattern="0[0-9]{9}"
                               title="Le numéro de téléphone doit contenir exactement 10 chiffres (ex: 0601020304)" required>
                    </div>

                    <div class="form-group">
                        <label for="adresse">Adresse postale</label>
                        <input type="text" id="adresse" name="adresse" class="form-control"
                               value="<%= (client.getAdresse() != null) ? client.getAdresse() : "" %>" required>
                    </div>

                    <div class="form-group">
                        <label for="numeroSecuriteSociale">Numéro de sécurité sociale (13 à 15 chiffres)</label>
                        <input type="text" id="numeroSecuriteSociale" name="numeroSecuriteSociale" class="form-control"
                               value="<%= (client.getNumeroSecuriteSociale() != null) ? client.getNumeroSecuriteSociale() : "" %>"
                               maxlength="15" pattern="[0-9]{13,15}"
                               title="Le numéro de sécurité sociale doit contenir entre 13 et 15 chiffres" required>
                    </div>
                <% } %>

                <div class="form-group">
                    <label for="motDePasse">Nouveau mot de passe (laisser vide pour ne pas changer)</label>
                    <input type="password" id="motDePasse" name="motDePasse" class="form-control" placeholder="••••••••">
                </div>

                <div style="display: flex; gap: 10px;">
                    <button type="submit" class="btn-submit">Enregistrer les modifications</button>
                    <button type="button" class="btn-action btn-action-secondary" onclick="toggleEditForm()">Annuler</button>
                </div>
            </form>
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
                    <a href="<%= ctx %>/client/sinistres" class="btn-action btn-action-secondary">
                        Mes sinistres
                    </a>
                    <a href="<%= ctx %>/client/assistant" class="btn-action btn-action-secondary">
                        Assistant IA
                    </a>
                <% } %>

                <% if (role == Role.AGENT) { %>
                    <a href="<%= ctx %>/agent/contrats" class="btn-action">
                        Gestion des contrats
                    </a>
                    <a href="<%= ctx %>/agent/remboursements" class="btn-action btn-action-secondary">
                        Gestion des remboursements
                    </a>
                    <a href="<%= ctx %>/agent/sinistres" class="btn-action btn-action-secondary">
                        Gestion des sinistres
                    </a>
                    <a href="<%= ctx %>/agent/statistiques" class="btn-action btn-action-secondary">
                        Statistiques &amp; KPIs
                    </a>
         
                <% } %>

                <% if (role == Role.ADMIN) { %>
                    <a href="<%= ctx %>/admin/utilisateurs" class="btn-action">
                        Administration des utilisateurs
                    </a>
                    <a href="<%= ctx %>/admin/assurances" class="btn-action btn-action-secondary">
                        Gestion des assurances &amp; garanties
                    </a>
                    <a href="<%= ctx %>/agent/contrats" class="btn-action btn-action-secondary">
                        Gestion des contrats
                    </a>
                    <a href="<%= ctx %>/agent/remboursements" class="btn-action btn-action-secondary">
                        Accès remboursements
                    </a>
                    <a href="<%= ctx %>/agent/sinistres" class="btn-action btn-action-secondary">
                        Accès sinistres
                    </a>
                    <a href="<%= ctx %>/agent/statistiques" class="btn-action btn-action-secondary">
                        Statistiques &amp; KPIs
                    </a>
                <% } %>

            </div>
        </div>
    </div>

    <script>
        function toggleEditForm() {
            const form = document.getElementById("editProfileForm");
            const btn = document.getElementById("btnToggleEdit");
            if (form.style.display === "none") {
                form.style.display = "block";
                btn.style.display = "none";
            } else {
                form.style.display = "none";
                btn.style.display = "inline-block";
            }
        }
    </script>

</body>
</html>