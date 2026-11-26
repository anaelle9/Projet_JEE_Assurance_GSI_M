<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Map" %>
<%@ page import="com.assurance.model.Garantie, com.assurance.model.Utilisateur, com.assurance.model.Role" %>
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
    List<Garantie> garanties = (List<Garantie>) request.getAttribute("garanties");
    Map<Long, Long> nbContrats = (Map<Long, Long>) request.getAttribute("nbContrats");
    Map<Long, Long> nbFormules = (Map<Long, Long>) request.getAttribute("nbFormules");
    Garantie garantieAModifier = (Garantie) request.getAttribute("garantieAModifier");
    String flash = (String) request.getAttribute("flashMessage");
    String flashError = (String) request.getAttribute("flashError");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Garanties - Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <%
        Utilisateur navU = (Utilisateur) session.getAttribute("currentUser");
        String navFile = (navU != null && navU.getRole() == Role.ADMIN)
                ? "/WEB-INF/views/includes/navbar-admin.jsp"
                : "/WEB-INF/views/includes/navbar-agent.jsp";
    %>
    <jsp:include page="<%= navFile %>"><jsp:param name="activePage" value="garanties"/></jsp:include>

    <main class="container wide">

        <% if (flash != null) { %>
            <div class="alert alert-success"><%= esc(flash) %></div>
        <% } %>
        <% if (flashError != null) { %>
            <div class="alert alert-error"><%= esc(flashError) %></div>
        <% } %>

        <!-- MODIFIER UNE GARANTIE -->
        <% if (garantieAModifier != null) { %>
            <section class="card">
                <h2>Modifier la garantie « <%= esc(garantieAModifier.getNom()) %> »</h2>
                <p class="muted" style="margin-bottom: 12px;">
                    Le plafond s'applique à tous les contrats qui contiennent cette garantie.
                </p>

                <form action="<%= ctx %>/agent/garanties" method="post">
                    <input type="hidden" name="action" value="modifier">
                    <input type="hidden" name="id" value="<%= garantieAModifier.getId() %>">

                    <div class="form-grid">
                        <div class="form-group">
                            <label for="nom-modif">Nom</label>
                            <input type="text" id="nom-modif" name="nom" maxlength="100" class="form-control"
                                   value="<%= esc(garantieAModifier.getNom()) %>" required>
                        </div>
                        <div class="form-group">
                            <label for="description-modif">Description</label>
                            <input type="text" id="description-modif" name="description" class="form-control"
                                   value="<%= esc(garantieAModifier.getDescription()) %>">
                        </div>
                        <div class="form-group">
                            <label for="plafond-modif">Plafond (€)</label>
                            <input type="number" id="plafond-modif" name="montantPlafond" min="0" step="0.01"
                                   class="form-control" value="<%= garantieAModifier.getMontantPlafond() %>" required>
                        </div>
                    </div>

                    <div class="action-links">
                        <button type="submit" class="btn-action">Enregistrer les modifications</button>
                        <a href="<%= ctx %>/agent/garanties" class="btn-action-secondary">Annuler</a>
                    </div>
                </form>
            </section>
        <% } %>

        <!-- LISTE DES GARANTIES -->
        <section class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Garanties</h1>
                    <p class="page-subtitle">Couvertures proposées dans les contrats. Pour associer une garantie à un contrat, passez par la page Contrats.</p>
                </div>
            </div>

            <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Garantie</th>
                        <th>Plafond</th>
                        <th>Formules</th>
                        <th>Contrats</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (garanties == null || garanties.isEmpty()) { %>
                    <tr><td colspan="5" class="muted">Aucune garantie.</td></tr>
                <% } else { for (Garantie g : garanties) {
                    long contrats = (nbContrats.get(g.getId()) != null) ? nbContrats.get(g.getId()) : 0L;
                    long formules = (nbFormules.get(g.getId()) != null) ? nbFormules.get(g.getId()) : 0L;
                %>
                    <tr>
                        <td>
                            <strong><%= esc(g.getNom()) %></strong><br>
                            <span class="muted"><%= (g.getDescription() != null) ? esc(g.getDescription()) : "-" %></span>
                        </td>
                        <td><%= String.format("%,.2f €", g.getMontantPlafond()) %></td>
                        <td><%= formules %></td>
                        <td><%= contrats %></td>
                        <td>
                            <div class="action-links">
                                <a href="<%= ctx %>/agent/garanties?action=modifier&amp;id=<%= g.getId() %>"
                                   class="btn-action-secondary btn-small">Modifier</a>
                                <% if (contrats == 0) { %>
                                    <form method="post" action="<%= ctx %>/agent/garanties" style="display:inline;"
                                          onsubmit="return confirm('Supprimer définitivement cette garantie ?');">
                                        <input type="hidden" name="action" value="supprimer">
                                        <input type="hidden" name="id" value="<%= g.getId() %>">
                                        <button type="submit" class="btn-resilier">Supprimer</button>
                                    </form>
                                <% } else { %>
                                    <span class="muted" title="Retirez-la d'abord des contrats concernés">Utilisée</span>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                <% } } %>
                </tbody>
            </table>
            </div>
        </section>

        <!-- AJOUTER UNE GARANTIE -->
        <section class="card">
            <h2>Ajouter une garantie</h2>

            <form action="<%= ctx %>/agent/garanties" method="post">
                <input type="hidden" name="action" value="ajouter">

                <div class="form-grid">
                    <div class="form-group">
                        <label for="nom">Nom</label>
                        <input type="text" id="nom" name="nom" maxlength="100" class="form-control"
                               placeholder="Ex : Dégâts des eaux" required>
                    </div>
                    <div class="form-group">
                        <label for="description">Description</label>
                        <input type="text" id="description" name="description" class="form-control">
                    </div>
                    <div class="form-group">
                        <label for="montantPlafond">Plafond (€)</label>
                        <input type="number" id="montantPlafond" name="montantPlafond" min="0" step="0.01"
                               class="form-control" required>
                    </div>
                </div>

                <button type="submit" class="btn-action">Ajouter la garantie</button>
            </form>
        </section>
    </main>
</body>
</html>
