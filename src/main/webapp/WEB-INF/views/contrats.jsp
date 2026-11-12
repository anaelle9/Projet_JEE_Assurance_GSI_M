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
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes Contrats - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <style>
        .badge-ACTIF { background: #def7ec; color: #03543f; }
        .badge-EN_ATTENTE { background: #fef3c7; color: #92400e; }
        .badge-SUSPENDU, .badge-RESILIE, .badge-EXPIRE { background: #fde8e8; color: #c81e1e; }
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
        <% if ("success".equals(request.getParameter("souscription"))) { %>
            <div class="alert alert-success">
                Votre demande de souscription a bien été enregistrée. Votre contrat est en attente de validation.
            </div>
        <% } %>

        <div class="card">
            <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 20px;">
                <div>
                    <h2 style="margin-bottom: 4px;">Mes contrats d'assurance</h2>
                    <p class="muted">Consultez vos polices actives et souscrivez une nouvelle couverture</p>
                </div>
                <a href="<%= ctx %>/client/souscrire" class="btn-primary" style="text-decoration: none;">
                    + Souscrire un contrat
                </a>
            </div>

            <% if (contrats == null || contrats.isEmpty()) { %>
                <p class="muted" style="padding: 20px 0; text-align: center;">
                    Vous n'avez aucun contrat d'assurance pour le moment.
                </p>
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
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Contrat c : contrats) {
                                StatutContrat st = c.getStatut();
                                String statutStr = (st != null) ? st.name() : "EN_ATTENTE";
                            %>
                                <tr>
                                    <td><strong><%= c.getNumeroContrat() %></strong></td>
                                    <td><%= (c.getTypeAssurance() != null) ? c.getTypeAssurance().getNom() : "-" %></td>
                                    <td><%= (c.getDateDebut() != null) ? c.getDateDebut().format(fmt) : "-" %></td>
                                    <td><%= (c.getDateFin() != null) ? c.getDateFin().format(fmt) : "-" %></td>
                                    <td><%= String.format("%.2f €", c.getPrime()) %></td>
                                    <td>
                                        <span class="badge badge-<%= statutStr %>"><%= statutStr %></span>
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