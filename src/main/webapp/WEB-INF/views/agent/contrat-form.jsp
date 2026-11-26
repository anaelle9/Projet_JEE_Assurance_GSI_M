<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.assurance.model.*" %>
<%@ page import="com.assurance.controller.AgentContratServlet.FormContrat" %>
<%!
    // Échappement HTML : protège la page contre l'injection de code (XSS)
    private static String esc(Object value) {
        if (value == null) return "";
        String s = value.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (char ch : s.toCharArray()) {
            switch (ch) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(ch);
            }
        }
        return sb.toString();
    }
%>
<%
    String ctx = request.getContextPath();
    FormContrat form = (FormContrat) request.getAttribute("form");
    Contrat contrat = (Contrat) request.getAttribute("contrat");
    boolean modification = (contrat != null);
    @SuppressWarnings("unchecked")
    List<String> erreurs = (List<String>) request.getAttribute("erreurs");
    @SuppressWarnings("unchecked")
    List<TypeAssurance> types = (List<TypeAssurance>) request.getAttribute("typesAssurance");
    @SuppressWarnings("unchecked")
    List<Client> clients = (List<Client>) request.getAttribute("clients");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= modification ? "Modifier un contrat" : "Nouveau contrat" %> - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <%
    Utilisateur navU = (Utilisateur) session.getAttribute("currentUser");
    String navFile = (navU != null && navU.getRole() == Role.ADMIN)
            ? "/WEB-INF/views/includes/navbar-admin.jsp"
            : "/WEB-INF/views/includes/navbar-agent.jsp";
    %>
    <jsp:include page="<%= navFile %>"><jsp:param name="activePage" value="contrats"/></jsp:include>

    <div class="container">
        <div class="card">
            <div class="header-row">
                <div>
                    <% if (modification) { %>
                        <h1 class="page-title">Modifier le contrat <%= esc(contrat.getNumeroContrat()) %></h1>
                        <p class="page-subtitle">
                            Client : <strong><%= esc(contrat.getClient().getPrenom() + " " + contrat.getClient().getNom()) %></strong>
                            &middot; Statut : <span class="badge badge-<%= contrat.getStatut().name() %>"><%= contrat.getStatut().name() %></span>
                        </p>
                    <% } else { %>
                        <h1 class="page-title">Nouveau contrat</h1>
                        <p class="page-subtitle">Le numéro de contrat est généré automatiquement</p>
                    <% } %>
                </div>
                <a href="<%= ctx %>/agent/contrats" class="btn-action-secondary">&larr; Retour aux contrats</a>
            </div>

            <% if (erreurs != null && !erreurs.isEmpty()) { %>
                <div class="alert alert-error">
                    <% for (String e : erreurs) { %>
                        <div><%= esc(e) %></div>
                    <% } %>
                </div>
            <% } %>

            <% if (types == null || types.isEmpty()) { %>
                <div class="empty-state">Aucun type d'assurance n'existe. Un administrateur doit d'abord en créer un.</div>
            <% } else if (!modification && (clients == null || clients.isEmpty())) { %>
                <div class="empty-state">Aucun client n'est enregistré.</div>
            <% } else { %>

            <form action="<%= ctx %>/agent/contrats" method="post" id="form-contrat">
                <input type="hidden" name="action" value="<%= modification ? "modifier" : "creer" %>">
                <% if (modification) { %>
                    <input type="hidden" name="id" value="<%= contrat.getId() %>">
                <% } %>

                <div class="form-grid">
                    <% if (!modification) { %>
                        <div class="form-group">
                            <label for="clientId">Client *</label>
                            <select id="clientId" name="clientId" class="form-control" required>
                                <option value="">-- Choisir un client --</option>
                                <% for (Client c : clients) {
                                    if (!c.isActif()) continue; %>
                                    <option value="<%= c.getId() %>" <%= c.getId().equals(form.getClientId()) ? "selected" : "" %>>
                                        <%= esc(c.getNom() + " " + c.getPrenom() + " - " + c.getEmail()) %>
                                    </option>
                                <% } %>
                            </select>
                        </div>
                    <% } %>

                    <div class="form-group">
                        <label for="typeAssuranceId">Type d'assurance *</label>
                        <select id="typeAssuranceId" name="typeAssuranceId" class="form-control" required>
                            <option value="">-- Choisir un type --</option>
                            <% for (TypeAssurance t : types) { %>
                                <option value="<%= t.getId() %>" data-prix="<%= t.getPrixDeBase() %>"
                                        <%= t.getId().equals(form.getTypeAssuranceId()) ? "selected" : "" %>>
                                    <%= esc(t.getNom()) %> (<%= String.format("%.2f €", t.getPrixDeBase()) %>)
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <% if (!modification) { %>
                        <div class="form-group">
                            <label for="statut">Statut initial *</label>
                            <select id="statut" name="statut" class="form-control" required>
                                <option value="EN_ATTENTE" <%= "EN_ATTENTE".equals(form.getStatut()) ? "selected" : "" %>>EN_ATTENTE</option>
                                <option value="ACTIF" <%= "ACTIF".equals(form.getStatut()) ? "selected" : "" %>>ACTIF</option>
                            </select>
                        </div>
                    <% } %>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label for="dateDebut">Date de début *</label>
                        <input type="date" id="dateDebut" name="dateDebut" class="form-control"
                               value="<%= esc(form.getDateDebut()) %>" required>
                    </div>
                    <div class="form-group">
                        <label for="dateFin">Date de fin *</label>
                        <input type="date" id="dateFin" name="dateFin" class="form-control"
                               value="<%= esc(form.getDateFin()) %>" required>
                    </div>
                    <div class="form-group">
                        <label for="prime">Prime annuelle (€) *</label>
                        <input type="number" id="prime" name="prime" class="form-control"
                               min="0.01" step="0.01" value="<%= esc(form.getPrime()) %>" required>
                    </div>
                </div>

                <h2 class="section-title">Garanties *</h2>
                <p class="muted" id="garanties-aide">Choisissez d'abord un type d'assurance.</p>

                <% for (TypeAssurance t : types) {
                    boolean typeChoisi = t.getId().equals(form.getTypeAssuranceId()); %>
                    <div class="formule-garanties-block garanties-type" data-type="<%= t.getId() %>"
                         style="<%= typeChoisi ? "" : "display:none;" %>">
                        <% if (t.getGaranties() == null || t.getGaranties().isEmpty()) { %>
                            <div class="empty-state">Ce type d'assurance ne propose aucune garantie.</div>
                        <% } else { %>
                            <div class="formule-garanties-options">
                                <% for (Garantie g : t.getGaranties()) {
                                    boolean coche = typeChoisi && form.getGarantieIds().contains(g.getId()); %>
                                    <label style="display:flex; gap:8px; align-items:flex-start; margin-bottom:8px;">
                                        <input type="checkbox" name="garantieIds" value="<%= g.getId() %>"
                                               <%= coche ? "checked" : "" %> <%= typeChoisi ? "" : "disabled" %>>
                                        <span>
                                            <strong><%= esc(g.getNom()) %></strong>
                                            <span class="muted">&middot; plafond <%= String.format("%,.0f €", g.getMontantPlafond()) %></span>
                                            <% if (g.getDescription() != null && !g.getDescription().isBlank()) { %>
                                                <br><span class="muted"><%= esc(g.getDescription()) %></span>
                                            <% } %>
                                        </span>
                                    </label>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                <% } %>

                <div class="action-links" style="margin-top: 20px;">
                    <button type="submit" class="btn-action">
                        <%= modification ? "Enregistrer les modifications" : "Créer le contrat" %>
                    </button>
                    <a href="<%= ctx %>/agent/contrats" class="btn-action-secondary">Annuler</a>
                </div>
            </form>
            <% } %>
        </div>
    </div>

    <script>
        // Affiche uniquement les garanties du type choisi. Les cases des autres types
        // sont désactivées pour ne pas être envoyées. Le serveur revérifie tout.
        (function () {
            var select = document.getElementById('typeAssuranceId');
            if (!select) return;
            var prime = document.getElementById('prime');
            var aide = document.getElementById('garanties-aide');
            var modification = <%= modification %>;

            function afficherGaranties(cocherTout) {
                var typeId = select.value;
                document.querySelectorAll('.garanties-type').forEach(function (bloc) {
                    var visible = bloc.getAttribute('data-type') === typeId;
                    bloc.style.display = visible ? '' : 'none';
                    bloc.querySelectorAll('input[type=checkbox]').forEach(function (cb) {
                        cb.disabled = !visible;
                        if (visible && cocherTout) cb.checked = true;
                        if (!visible) cb.checked = false;
                    });
                });
                aide.style.display = typeId ? 'none' : '';
            }

            select.addEventListener('change', function () {
                // Nouveau type : on propose toutes ses garanties et son prix de base
                afficherGaranties(true);
                var option = select.options[select.selectedIndex];
                var prix = option ? option.getAttribute('data-prix') : null;
                if (prix && (!modification || !prime.value)) {
                    prime.value = parseFloat(prix).toFixed(2);
                }
            });

            afficherGaranties(false);
        })();
    </script>

</body>
</html>
