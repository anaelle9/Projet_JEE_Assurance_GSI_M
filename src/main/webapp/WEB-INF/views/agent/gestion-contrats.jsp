<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.assurance.model.*" %>
<%
    String ctx = request.getContextPath();
    @SuppressWarnings("unchecked")
    List<Contrat> contrats = (List<Contrat>) request.getAttribute("contrats");
    @SuppressWarnings("unchecked")
    List<Garantie> toutesGaranties = (List<Garantie>) request.getAttribute("toutesGaranties");
    String q = (String) request.getAttribute("q");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestion des contrats - Portail Assurance</title>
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

    <div class="container wide">
        <% String msg = request.getParameter("msg"); %>
        <% if ("ok".equals(msg) || "modifie".equals(msg)) { %>
            <div class="alert alert-success">Le contrat a été mis à jour avec succès.</div>
        <% } else if ("cree".equals(msg)) { %>
            <div class="alert alert-success">Le contrat a été créé avec succès.</div>
        <% } %>

        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Gestion des contrats &amp; garanties</h1>
                    <p class="page-subtitle">Recherchez un contrat, gérez son statut ou associez des garanties</p>
                </div>
                <a href="<%= ctx %>/agent/contrats?action=nouveau" class="btn-action">+ Nouveau contrat</a>
            </div>

            <form action="<%= ctx %>/agent/contrats" method="get" class="form-row" style="margin-bottom: 24px;">
                <div class="form-group">
                    <label for="q">Rechercher (N° contrat, nom ou email client)</label>
                    <input type="text" id="q" name="q" class="form-control"
                           placeholder="Ex: CT-2026, Durand, client1@assurance.fr..."
                           value="<%= (q != null) ? q : "" %>">
                </div>
                <button type="submit" class="btn-action">Rechercher</button>
                <% if (q != null && !q.isEmpty()) { %>
                    <a href="<%= ctx %>/agent/contrats" class="btn-action-secondary">Réinitialiser</a>
                <% } %>
            </form>

            <% if (contrats == null || contrats.isEmpty()) { %>
                <div class="empty-state">Aucun contrat ne correspond à votre recherche.</div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>N° Contrat</th>
                                <th>Client</th>
                                <th>Formule &amp; Période</th>
                                <th>Statut</th>
                                <th>Garanties associées</th>
                                <th>Cycle de vie</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Contrat c : contrats) {
                                StatutContrat st = c.getStatut();
                                String statutStr = (st != null) ? st.name() : "EN_ATTENTE";
                            %>
                                <tr>
                                    <td>
                                        <strong><%= c.getNumeroContrat() %></strong><br>
                                        <span class="muted"><%= String.format("%.2f € / an", c.getPrime()) %></span>
                                    </td>
                                    <td>
                                        <a href="<%= ctx %>/agent/clients?id=<%= c.getClient().getId() %>"><strong><%= c.getClient().getPrenom() + " " + c.getClient().getNom() %></strong></a><br>
                                        <span class="muted"><%= c.getClient().getEmail() %></span>
                                    </td>
                                    <td>
                                        <strong><%= c.getTypeAssurance().getNom() %></strong><br>
                                        <span class="muted">
                                            <%= (c.getDateDebut() != null) ? c.getDateDebut().format(fmt) : "-" %>
                                            &rarr;
                                            <%= (c.getDateFin() != null) ? c.getDateFin().format(fmt) : "-" %>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge badge-<%= statutStr %>"><%= statutStr %></span>
                                    </td>
                                    <td>
                                        <% if (c.getGaranties() != null && !c.getGaranties().isEmpty()) { %>
                                            <ul class="garanties-list" style="margin-top:0; margin-bottom:8px;">
                                                <% for (Garantie g : c.getGaranties()) { %>
                                                    <li>
                                                        <%= g.getNom() %>
                                                        <form action="<%= ctx %>/agent/contrats" method="post" style="display:inline;">
                                                            <input type="hidden" name="action" value="retirerGarantie">
                                                            <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                            <input type="hidden" name="garantieId" value="<%= g.getId() %>">
                                                            <button type="submit" title="Retirer"
                                                                    style="border:none;background:none;color:#dc2626;cursor:pointer;font-weight:700;">&times;</button>
                                                        </form>
                                                    </li>
                                                <% } %>
                                            </ul>
                                        <% } %>
                                        <% if (toutesGaranties != null && !toutesGaranties.isEmpty()) { %>
                                            <form action="<%= ctx %>/agent/contrats" method="post" style="display:flex;gap:6px;">
                                                <input type="hidden" name="action" value="ajouterGarantie">
                                                <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                <select name="garantieId" class="form-control" style="padding:4px 8px;font-size:12px;">
                                                    <% for (Garantie gOpt : toutesGaranties) { %>
                                                        <option value="<%= gOpt.getId() %>"><%= gOpt.getNom() %></option>
                                                    <% } %>
                                                </select>
                                                <button type="submit" class="btn-action-secondary btn-small">+ Associer</button>
                                            </form>
                                        <% } %>
                                    </td>
                                    <td>
                                        <div class="action-links">
                                            <% if (st != StatutContrat.RESILIE) { %>
                                                <a href="<%= ctx %>/agent/contrats?action=modifier&amp;id=<%= c.getId() %>" class="btn-action-secondary btn-small">Modifier</a>
                                            <% } %>
                                            <% if (st != StatutContrat.ACTIF && st != StatutContrat.RESILIE) { %>
                                                <form action="<%= ctx %>/agent/contrats" method="post" style="display:inline;">
                                                    <input type="hidden" name="action" value="activer">
                                                    <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                    <button type="submit" class="btn-action btn-small">Activer</button>
                                                </form>
                                            <% } %>
                                            <% if (st == StatutContrat.ACTIF) { %>
                                                <form action="<%= ctx %>/agent/contrats" method="post" style="display:inline;">
                                                    <input type="hidden" name="action" value="suspendre">
                                                    <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                    <button type="submit" class="btn-action-secondary btn-small">Suspendre</button>
                                                </form>
                                            <% } %>
                                            <% if (st == StatutContrat.ACTIF || st == StatutContrat.EXPIRE) { %>
                                                <form action="<%= ctx %>/agent/contrats" method="post" style="display:inline;">
                                                    <input type="hidden" name="action" value="renouveler">
                                                    <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                    <button type="submit" class="btn-action-secondary btn-small">Renouveler</button>
                                                </form>
                                            <% } %>
                                            <% if (st != StatutContrat.RESILIE) { %>
                                                <form action="<%= ctx %>/agent/contrats" method="post" style="display:inline;"
                                                      onsubmit="return confirm('Résilier définitivement ce contrat ?');">
                                                    <input type="hidden" name="action" value="resilier">
                                                    <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                    <button type="submit" class="btn-resilier">Résilier</button>
                                                </form>
                                            <% } %>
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