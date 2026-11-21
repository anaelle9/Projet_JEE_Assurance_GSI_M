<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="com.assurance.model.Contrat" %>
<%@ page import="com.assurance.model.Sinistre" %>
<%@ page import="com.assurance.model.TypeSinistre" %>

<%!
    // Échapper les textes issus de la base avant de les afficher en HTML.
    private String html(String valeur) {
        if (valeur == null) return "";
        return valeur.replace("&", "&amp;")
                     .replace("<", "&lt;")
                     .replace(">", "&gt;")
                     .replace("\"", "&quot;")
                     .replace("'", "&#39;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<Contrat> contrats = (List<Contrat>) request.getAttribute("contratsActifs");
    List<Sinistre> sinistres = (List<Sinistre>) request.getAttribute("sinistres");
    TypeSinistre[] types = (TypeSinistre[]) request.getAttribute("typesSinistre");
    String message = (String) request.getAttribute("messageSinistre");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mes sinistres - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <nav class="navbar">
        <a class="navbar-brand" href="<%= ctx %>/dashboard">Portail Assurance</a>
        <div class="nav-links">
            <a href="<%= ctx %>/dashboard">Tableau de bord</a>
            <a href="<%= ctx %>/client/contrats">Mes contrats</a>
            <a href="<%= ctx %>/client/sinistres" class="active">Mes sinistres</a>
        </div>
        <a href="<%= ctx %>/logout" class="btn-logout">Se déconnecter</a>
    </nav>

    <main class="container wide">
        <div class="header-row">
            <div>
                <h1 class="page-title">Mes sinistres</h1>
                <p class="page-subtitle">Déclarez un sinistre et suivez son traitement.</p>
            </div>
            <a href="<%= ctx %>/client/contrats" class="btn-secondary">Voir mes contrats</a>
        </div>

        <% if (message != null) { %>
            <div class="alert alert-success"><%= html(message) %></div>
        <% } %>

        <section class="card">
            <h2>Déclarer un sinistre</h2>

            <% if (contrats == null || contrats.isEmpty()) { %>
                <div class="empty-state">
                    Aucun contrat actif ne permet de déclarer un sinistre pour le moment.
                    Vérifiez le statut de vos contrats dans « Mes contrats ».
                </div>
            <% } else { %>
                <form action="<%= ctx %>/client/sinistres" method="post">
                    <div class="form-grid">
                        <div class="form-group">
                            <label for="contratId">Contrat concerné</label>
                            <select id="contratId" name="contratId" class="form-control" required>
                                <% for (Contrat contrat : contrats) { %>
                                    <option value="<%= contrat.getId() %>">
                                        <%= html(contrat.getNumeroContrat()) %> — <%= html(contrat.getTypeAssurance().getNom()) %>
                                    </option>
                                <% } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="typeSinistre">Type de sinistre</label>
                            <select id="typeSinistre" name="typeSinistre" class="form-control" required>
                                <% if (types != null) { for (TypeSinistre type : types) { %>
                                    <option value="<%= type.name() %>"><%= type.name().replace('_', ' ') %></option>
                                <% } } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label for="dateSurvenance">Date de survenance</label>
                            <input id="dateSurvenance" type="date" name="dateSurvenance"
                                   class="form-control" max="<%= LocalDate.now() %>" required>
                        </div>
                        <div class="form-group">
                            <label for="montantEstime">Montant estimé (€)</label>
                            <input id="montantEstime" type="number" name="montantEstime"
                                   class="form-control" min="0" step="0.01" required>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="description">Description des dommages</label>
                        <textarea id="description" name="description" class="form-control"
                                  rows="5" maxlength="5000" required
                                  placeholder="Décrivez les circonstances et les dommages constatés..."></textarea>
                    </div>
                    <button type="submit" class="btn-primary">Envoyer ma déclaration</button>
                </form>
            <% } %>
        </section>

        <section class="card">
            <h2>Suivi de mes sinistres</h2>
            <% if (sinistres == null || sinistres.isEmpty()) { %>
                <div class="empty-state">Vous n'avez encore déclaré aucun sinistre.</div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Numéro</th>
                                <th>Contrat</th>
                                <th>Type</th>
                                <th>Survenance</th>
                                <th>Déclaration</th>
                                <th>Statut</th>
                                <th>Indemnisation</th>
                                <th>Commentaire agent</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Sinistre s : sinistres) { %>
                                <tr>
                                    <td><%= html(s.getNumeroSinistre()) %></td>
                                    <td><%= html(s.getContrat().getNumeroContrat()) %></td>
                                    <td><%= s.getTypeSinistre() %></td>
                                    <td><%= s.getDateSurvenance() %></td>
                                    <td><%= s.getDateDeclaration() %></td>
                                    <td>
                                        <span class="badge badge-<%= s.getStatut().name() %>">
                                            <%= s.getStatut().name().replace('_', ' ') %>
                                        </span>
                                    </td>
                                    <td><%= s.getMontantIndemnisation() == null ? "—" : s.getMontantIndemnisation() + " €" %></td>
                                    <td><%= html(s.getCommentaireAgent()) %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </section>
    </main>
</body>
</html>
