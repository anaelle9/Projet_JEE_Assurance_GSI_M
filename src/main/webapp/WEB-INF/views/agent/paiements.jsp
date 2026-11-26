<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.time.LocalDate, com.assurance.model.Paiement, com.assurance.model.Contrat, com.assurance.model.ModePaiement, com.assurance.model.StatutPaiement, com.assurance.model.Utilisateur, com.assurance.model.Role" %>
<%
    List<Paiement> paiements = (List<Paiement>) request.getAttribute("paiements");
    List<Contrat> contrats = (List<Contrat>) request.getAttribute("contrats");
    ModePaiement[] modes = (ModePaiement[]) request.getAttribute("modes");
    String flash = (String) request.getAttribute("flashMessage");
    String flashError = (String) request.getAttribute("flashError");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tous les paiements - Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>
    <%
		    Utilisateur navU = (Utilisateur) session.getAttribute("currentUser");
		    String navFile = (navU != null && navU.getRole() == Role.ADMIN)
		            ? "/WEB-INF/views/includes/navbar-admin.jsp"
		            : "/WEB-INF/views/includes/navbar-agent.jsp";
		%>
		<jsp:include page="<%= navFile %>"><jsp:param name="activePage" value="paiements"/></jsp:include>

    <main class="container wide">

        <% if (flash != null) { %>
            <div class="alert alert-success"><%= flash %></div>
        <% } %>
        <% if (flashError != null) { %>
            <div class="alert alert-error"><%= flashError %></div>
        <% } %>

        <!-- ENREGISTRER UN PAIEMENT -->
        <section class="card">
            <h2>Enregistrer un paiement</h2>

            <% if (contrats == null || contrats.isEmpty()) { %>
                <p class="muted">Aucun contrat ne peut recevoir de paiement.</p>
            <% } else { %>
            <form method="post" action="<%= ctx %>/agent/paiements">
                <input type="hidden" name="action" value="enregistrer">

                <div class="form-grid">
                    <div class="form-group">
                        <label for="contratId">Contrat</label>
                        <select id="contratId" name="contratId" class="form-control" required>
                            <option value="">-- Choisir un contrat --</option>
                            <% for (Contrat c : contrats) { %>
                                <option value="<%= c.getId() %>" data-prime="<%= c.getPrime() %>">
                                    <%= c.getNumeroContrat() %> - <%= c.getClient().getPrenom() %> <%= c.getClient().getNom() %>
                                    (<%= c.getTypeAssurance().getNom() %>, <%= c.getStatut() %>)
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label for="montant">Montant (€)</label>
                        <input type="number" id="montant" name="montant" min="0.01" step="0.01"
                               class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label for="mode">Mode de paiement</label>
                        <select id="mode" name="mode" class="form-control" required>
                            <% for (ModePaiement m : modes) { %>
                                <option value="<%= m %>"><%= m %></option>
                            <% } %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label for="dateEcheance">Date d'échéance</label>
                        <input type="date" id="dateEcheance" name="dateEcheance" class="form-control"
                               value="<%= LocalDate.now() %>" required>
                    </div>

                    <div class="form-group">
                        <label for="statut">Statut</label>
                        <select id="statut" name="statut" class="form-control">
                            <option value="VALIDE">Payé (reçu aujourd'hui)</option>
                            <option value="EN_ATTENTE">En attente (échéance à venir)</option>
                        </select>
                    </div>
                </div>

                <button type="submit" class="btn-action">Enregistrer le paiement</button>
            </form>
            <% } %>
        </section>

        <!-- TOUS LES PAIEMENTS -->
        <section class="card">
            <h2>Tous les paiements</h2>
            <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Référence</th>
                        <th>Client</th>
                        <th>Contrat</th>
                        <th>Montant</th>
                        <th>Échéance</th>
                        <th>Payé le</th>
                        <th>Mode</th>
                        <th>Statut</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                <% if (paiements == null || paiements.isEmpty()) { %>
                    <tr><td colspan="9" class="muted">Aucun paiement.</td></tr>
                <% } else { for (Paiement p : paiements) { %>
                    <tr>
                        <td><%= p.getIdentifiantTransaction() %></td>
                        <td><%= p.getContrat().getClient().getPrenom() %> <%= p.getContrat().getClient().getNom() %></td>
                        <td><%= p.getContrat().getNumeroContrat() %></td>
                        <td><%= p.getMontant() %> €</td>
                        <td><%= p.getDateEcheance() %></td>
                        <td><%= p.getDatePaiement() == null ? "-" : p.getDatePaiement().toLocalDate() %></td>
                        <td><%= p.getModePaiement() %></td>
                        <td><span class="badge badge-<%= p.getStatut() %>"><%= p.getStatut() %></span></td>
                        <td>
                            <% if (p.getStatut() == StatutPaiement.EN_ATTENTE) { %>
                                <div class="action-links">
                                    <form method="post" action="<%= ctx %>/agent/paiements" style="display:inline;">
                                        <input type="hidden" name="action" value="valider">
                                        <input type="hidden" name="id" value="<%= p.getId() %>">
                                        <button type="submit" class="btn-action btn-small">Valider</button>
                                    </form>
                                    <form method="post" action="<%= ctx %>/agent/paiements" style="display:inline;">
                                        <input type="hidden" name="action" value="echouer">
                                        <input type="hidden" name="id" value="<%= p.getId() %>">
                                        <button type="submit" class="btn-action-secondary btn-small">Échec</button>
                                    </form>
                                </div>
                            <% } else { %>
                                <span class="muted">-</span>
                            <% } %>
                        </td>
                    </tr>
                <% } } %>
                </tbody>
            </table>
            </div>
        </section>
    </main>

    <script>
        // Propose la prime du contrat choisi comme montant
        document.getElementById('contratId')?.addEventListener('change', function () {
            var option = this.options[this.selectedIndex];
            var prime = option ? option.getAttribute('data-prime') : null;
            if (prime) {
                document.getElementById('montant').value = parseFloat(prime).toFixed(2);
            }
        });
    </script>
</body>
</html>
