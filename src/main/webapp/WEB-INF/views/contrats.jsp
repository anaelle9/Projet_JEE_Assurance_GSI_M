<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.assurance.model.Contrat, com.assurance.model.Garantie, com.assurance.model.StatutContrat, com.assurance.model.Utilisateur" %>
<%
    String ctx = request.getContextPath();
    Utilisateur u = (Utilisateur) session.getAttribute("currentUser");
    @SuppressWarnings("unchecked")
    List<Contrat> contrats = (List<Contrat>) request.getAttribute("contrats");
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes Contrats - Portail Assurance</title>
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

    <div class="container wide">
        <% if ("souscription_ok".equals(msg) || "success".equals(request.getParameter("souscription"))) { %>
            <div class="alert alert-success">
                Votre demande de souscription a bien été enregistrée. Votre contrat est en attente de validation.
            </div>
        <% } else if ("resiliation_ok".equals(msg)) { %>
            <div class="alert alert-success">
                Votre contrat a bien été résilié.
            </div>
        <% } else if ("renouvellement_ok".equals(msg)) { %>
            <div class="alert alert-success">
                Votre contrat a bien été renouvelé pour 1 an supplémentaire.
            </div>
        <% } %>

        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Mes contrats d'assurance</h1>
                    <p class="page-subtitle">Consultez vos polices, leurs garanties incluses, ou renouvelez/résiliez un contrat</p>
                </div>
                <a href="<%= ctx %>/client/souscrire" class="btn-action">
                    + Souscrire un contrat
                </a>
            </div>

            <% if (contrats == null || contrats.isEmpty()) { %>
                <div class="empty-state">
                    Vous n'avez aucun contrat d'assurance pour le moment.
                </div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>N° Contrat</th>
                                <th>Formule</th>
                                <th>Garanties associées</th>
                                <th>Période</th>
                                <th>Prime</th>
                                <th>Statut</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Contrat c : contrats) {
                                StatutContrat st = c.getStatut();
                                String statutStr = (st != null) ? st.name() : "EN_ATTENTE";
                                boolean resiliable = (st == StatutContrat.ACTIF || st == StatutContrat.EN_ATTENTE);
                                boolean renouvelable = (st == StatutContrat.ACTIF || st == StatutContrat.EXPIRE);
                            %>
                                <tr>
                                    <td><strong><%= c.getNumeroContrat() %></strong></td>
                                    <td><%= (c.getTypeAssurance() != null) ? c.getTypeAssurance().getNom() : "-" %></td>
                                    <td>
                                        <% if (c.getGaranties() != null && !c.getGaranties().isEmpty()) { %>
                                            <ul class="garanties-list" style="margin-top:0;">
                                                <% for (Garantie g : c.getGaranties()) { %>
                                                    <li><%= g.getNom() %> (<%= String.format("%.0f €", g.getMontantPlafond()) %>)</li>
                                                <% } %>
                                            </ul>
                                        <% } else { %>
                                            <span class="muted">Aucune garantie</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <%= (c.getDateDebut() != null) ? c.getDateDebut().format(fmt) : "-" %>
                                        &rarr;
                                        <%= (c.getDateFin() != null) ? c.getDateFin().format(fmt) : "-" %>
                                    </td>
                                    <td><strong><%= String.format("%.2f €", c.getPrime()) %></strong></td>
                                    <td>
                                        <span class="badge badge-<%= statutStr %>"><%= statutStr %></span>
                                    </td>
                                    <td>
                                        <div class="action-links">
                                            <% if (renouvelable) { %>
                                                <form action="<%= ctx %>/client/contrats" method="post" style="display:inline;"
                                                      onsubmit="return confirm('Renouveler le contrat <%= c.getNumeroContrat() %> pour 1 an ?');">
                                                    <input type="hidden" name="action" value="renouveler">
                                                    <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                    <button type="submit" class="btn-action-secondary btn-small">Renouveler</button>
                                                </form>
                                            <% } %>
                                            <% if (resiliable) { %>
                                                <form action="<%= ctx %>/client/contrats" method="post" style="display:inline;"
                                                      onsubmit="return confirm('Confirmer la résiliation du contrat <%= c.getNumeroContrat() %> ?');">
                                                    <input type="hidden" name="action" value="resilier">
                                                    <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                    <button type="submit" class="btn-resilier">Résilier</button>
                                                </form>
                                            <% } %>
                                            <% if (!renouvelable && !resiliable) { %>
                                                <span style="color: #94a3b8; font-size: 12px;">-</span>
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