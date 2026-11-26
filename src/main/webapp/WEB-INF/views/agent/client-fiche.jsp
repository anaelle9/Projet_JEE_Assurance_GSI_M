<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.assurance.model.*" %>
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
    Client client = (Client) request.getAttribute("client");
    @SuppressWarnings("unchecked")
    List<Contrat> contrats = (List<Contrat>) request.getAttribute("contrats");
    @SuppressWarnings("unchecked")
    List<Sinistre> sinistres = (List<Sinistre>) request.getAttribute("sinistres");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Fiche client - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <%
    Utilisateur navU = (Utilisateur) session.getAttribute("currentUser");
    String navFile = (navU != null && navU.getRole() == Role.ADMIN)
            ? "/WEB-INF/views/includes/navbar-admin.jsp"
            : "/WEB-INF/views/includes/navbar-agent.jsp";
    %>
    <jsp:include page="<%= navFile %>"><jsp:param name="activePage" value="clients"/></jsp:include>

    <div class="container wide">
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title"><%= esc(client.getPrenom() + " " + client.getNom()) %></h1>
                    <p class="page-subtitle">Fiche client</p>
                </div>
                <div class="action-links">
                    <a href="<%= ctx %>/agent/clients" class="btn-action-secondary">&larr; Retour à la liste</a>
                    <a href="<%= ctx %>/agent/contrats?action=nouveau&amp;clientId=<%= client.getId() %>" class="btn-action">+ Nouveau contrat</a>
                </div>
            </div>

            <div class="info-grid">
                <div class="info-item">
                    <div class="info-label">Email</div>
                    <div class="info-value"><%= esc(client.getEmail()) %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Téléphone</div>
                    <div class="info-value"><%= esc(client.getTelephone()) %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Adresse</div>
                    <div class="info-value"><%= esc(client.getAdresse()) %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">N° sécurité sociale</div>
                    <div class="info-value"><%= esc(client.getNumeroSecuriteSociale()) %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Inscrit le</div>
                    <div class="info-value"><%= (client.getDateCreation() != null) ? client.getDateCreation().format(fmt) : "-" %></div>
                </div>
                <div class="info-item">
                    <div class="info-label">Compte</div>
                    <div class="info-value"><%= client.isActif() ? "Actif" : "Désactivé" %></div>
                </div>
            </div>
        </div>

        <div class="card">
            <h2 class="section-title">Contrats (<%= (contrats != null) ? contrats.size() : 0 %>)</h2>
            <% if (contrats == null || contrats.isEmpty()) { %>
                <div class="empty-state">Ce client n'a aucun contrat.</div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>N° Contrat</th>
                                <th>Formule</th>
                                <th>Période</th>
                                <th>Prime</th>
                                <th>Statut</th>
                                <th>Garanties</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Contrat c : contrats) {
                                String st = (c.getStatut() != null) ? c.getStatut().name() : "EN_ATTENTE";
                            %>
                                <tr>
                                    <td><strong><%= esc(c.getNumeroContrat()) %></strong></td>
                                    <td><%= esc(c.getTypeAssurance().getNom()) %></td>
                                    <td>
                                        <%= (c.getDateDebut() != null) ? c.getDateDebut().format(fmt) : "-" %>
                                        &rarr;
                                        <%= (c.getDateFin() != null) ? c.getDateFin().format(fmt) : "-" %>
                                    </td>
                                    <td><%= String.format("%.2f €", c.getPrime()) %></td>
                                    <td><span class="badge badge-<%= st %>"><%= st %></span></td>
                                    <td>
                                        <% if (c.getGaranties() == null || c.getGaranties().isEmpty()) { %>
                                            <span class="muted">Aucune</span>
                                        <% } else {
                                            StringBuilder noms = new StringBuilder();
                                            for (Garantie g : c.getGaranties()) {
                                                if (noms.length() > 0) noms.append(", ");
                                                noms.append(g.getNom());
                                            } %>
                                            <%= esc(noms) %>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if (c.getStatut() != StatutContrat.RESILIE) { %>
                                            <a href="<%= ctx %>/agent/contrats?action=modifier&amp;id=<%= c.getId() %>" class="btn-action-secondary btn-small">Modifier</a>
                                        <% } %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>

        <div class="card">
            <h2 class="section-title">Sinistres (<%= (sinistres != null) ? sinistres.size() : 0 %>)</h2>
            <% if (sinistres == null || sinistres.isEmpty()) { %>
                <div class="empty-state">Aucun sinistre déclaré.</div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>N° Sinistre</th>
                                <th>Déclaré le</th>
                                <th>Type</th>
                                <th>Contrat</th>
                                <th>Montant estimé</th>
                                <th>Statut</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Sinistre s : sinistres) {
                                String st = (s.getStatut() != null) ? s.getStatut().name() : "DECLARE";
                            %>
                                <tr>
                                    <td><a href="<%= ctx %>/agent/sinistres?id=<%= s.getId() %>"><strong><%= esc(s.getNumeroSinistre()) %></strong></a></td>
                                    <td><%= (s.getDateDeclaration() != null) ? s.getDateDeclaration().format(fmt) : "-" %></td>
                                    <td><%= esc(s.getTypeSinistre()) %></td>
                                    <td><%= (s.getContrat() != null) ? esc(s.getContrat().getNumeroContrat()) : "-" %></td>
                                    <td><%= (s.getMontantEstime() != null) ? String.format("%.2f €", s.getMontantEstime()) : "-" %></td>
                                    <td><span class="badge badge-<%= st %>"><%= st %></span></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>
    </div>

</body>
</html>
