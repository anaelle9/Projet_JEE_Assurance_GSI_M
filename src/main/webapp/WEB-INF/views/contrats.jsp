<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="com.assurance.model.Contrat, com.assurance.model.StatutContrat, com.assurance.model.Utilisateur" %>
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

    <div class="container">
        <% if ("souscription_ok".equals(msg) || "success".equals(request.getParameter("souscription"))) { %>
            <div class="alert alert-success">
                Votre demande de souscription a bien été enregistrée. Votre contrat est en attente de validation.
            </div>
        <% } else if ("resiliation_ok".equals(msg)) { %>
            <div class="alert alert-success">
                Votre contrat a bien été résilié.
            </div>
        <% } %>

        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Mes contrats d'assurance</h1>
                    <p class="page-subtitle">Consultez vos polices d'assurance et souscrivez une nouvelle couverture</p>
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
                                <th>Date début</th>
                                <th>Date fin</th>
                                <th>Prime annuelle</th>
                                <th>Statut</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Contrat c : contrats) {
                                StatutContrat st = c.getStatut();
                                String statutStr = (st != null) ? st.name() : "EN_ATTENTE";
                                boolean resiliable = (st == StatutContrat.ACTIF || st == StatutContrat.EN_ATTENTE);
                            %>
                                <tr>
                                    <td><strong><%= c.getNumeroContrat() %></strong></td>
                                    <td><%= (c.getTypeAssurance() != null) ? c.getTypeAssurance().getNom() : "-" %></td>
                                    <td><%= (c.getDateDebut() != null) ? c.getDateDebut().format(fmt) : "-" %></td>
                                    <td><%= (c.getDateFin() != null) ? c.getDateFin().format(fmt) : "-" %></td>
                                    <td><strong><%= String.format("%.2f €", c.getPrime()) %></strong></td>
                                    <td>
                                        <span class="badge badge-<%= statutStr %>"><%= statutStr %></span>
                                    </td>
                                    <td>
                                        <% if (resiliable) { %>
                                            <form action="<%= ctx %>/client/contrats" method="post" style="display:inline;"
                                                  onsubmit="return confirm('Confirmer la résiliation du contrat <%= c.getNumeroContrat() %> ?');">
                                                <input type="hidden" name="action" value="resilier">
                                                <input type="hidden" name="contratId" value="<%= c.getId() %>">
                                                <button type="submit" class="btn-resilier">Résilier</button>
                                            </form>
                                        <% } else { %>
                                            <span style="color: #94a3b8; font-size: 12px;">-</span>
                                        <% } %>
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