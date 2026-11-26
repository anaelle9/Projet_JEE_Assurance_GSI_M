<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Map" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.assurance.model.Client, com.assurance.model.Utilisateur, com.assurance.model.Role" %>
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
    @SuppressWarnings("unchecked")
    List<Client> clients = (List<Client>) request.getAttribute("clients");
    @SuppressWarnings("unchecked")
    Map<Long, Long> nbContrats = (Map<Long, Long>) request.getAttribute("nbContratsParClient");
    String q = (String) request.getAttribute("q");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Clients - Portail Assurance</title>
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
                    <h1 class="page-title">Clients</h1>
                    <p class="page-subtitle">Consultez les clients, leurs coordonnées et leurs contrats</p>
                </div>
            </div>

            <form action="<%= ctx %>/agent/clients" method="get" class="form-row" style="margin-bottom: 24px;">
                <div class="form-group">
                    <label for="q">Rechercher (nom, prénom, email ou téléphone)</label>
                    <input type="text" id="q" name="q" class="form-control"
                           placeholder="Ex: Durand, client1@assurance.fr, 06..."
                           value="<%= esc(q) %>">
                </div>
                <button type="submit" class="btn-action">Rechercher</button>
                <% if (q != null && !q.isEmpty()) { %>
                    <a href="<%= ctx %>/agent/clients" class="btn-action-secondary">Réinitialiser</a>
                <% } %>
            </form>

            <% if (clients == null || clients.isEmpty()) { %>
                <div class="empty-state">Aucun client ne correspond à votre recherche.</div>
            <% } else { %>
                <p class="muted" style="margin-bottom: 12px;"><%= clients.size() %> client(s)</p>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Client</th>
                                <th>Téléphone</th>
                                <th>Adresse</th>
                                <th>Inscrit le</th>
                                <th>Contrats</th>
                                <th>Compte</th>
                                <th></th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Client c : clients) {
                                long nb = (nbContrats != null && nbContrats.get(c.getId()) != null) ? nbContrats.get(c.getId()) : 0L;
                            %>
                                <tr>
                                    <td>
                                        <strong><%= esc(c.getPrenom() + " " + c.getNom()) %></strong><br>
                                        <span class="muted"><%= esc(c.getEmail()) %></span>
                                    </td>
                                    <td><%= esc(c.getTelephone()) %></td>
                                    <td><%= esc(c.getAdresse()) %></td>
                                    <td><%= (c.getDateCreation() != null) ? c.getDateCreation().format(fmt) : "-" %></td>
                                    <td><strong><%= nb %></strong></td>
                                    <td>
                                        <% if (c.isActif()) { %>
                                            <span class="badge badge-ACTIF">ACTIF</span>
                                        <% } else { %>
                                            <span class="badge badge-SUSPENDU">DÉSACTIVÉ</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <div class="action-links">
                                            <a href="<%= ctx %>/agent/clients?id=<%= c.getId() %>" class="btn-action-secondary btn-small">Voir la fiche</a>
                                            <a href="<%= ctx %>/agent/contrats?action=nouveau&amp;clientId=<%= c.getId() %>" class="btn-action btn-small">+ Contrat</a>
                                        </div>
                                    </td>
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
