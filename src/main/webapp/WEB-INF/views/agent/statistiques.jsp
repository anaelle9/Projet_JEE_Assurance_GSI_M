<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<%@ page import="com.assurance.model.Role, com.assurance.model.Utilisateur" %>
<%!
    private String html(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
%>
<%
    String ctx = request.getContextPath();
    Utilisateur u = (Utilisateur) session.getAttribute("currentUser");

    long totalClients = (Long) request.getAttribute("totalClients");
    long totalAgents = (Long) request.getAttribute("totalAgents");
    long totalContrats = (Long) request.getAttribute("totalContrats");
    long totalSinistres = (Long) request.getAttribute("totalSinistres");

    @SuppressWarnings("unchecked")
    Map<String, Long> contratsParStatut = (Map<String, Long>) request.getAttribute("contratsParStatut");
    @SuppressWarnings("unchecked")
    Map<String, Long> contratsParType = (Map<String, Long>) request.getAttribute("contratsParType");
    @SuppressWarnings("unchecked")
    Map<String, Double> primesParType = (Map<String, Double>) request.getAttribute("primesParType");
    @SuppressWarnings("unchecked")
    Map<String, Long> sinistresParStatut = (Map<String, Long>) request.getAttribute("sinistresParStatut");
    @SuppressWarnings("unchecked")
    Map<String, Long> sinistresParType = (Map<String, Long>) request.getAttribute("sinistresParType");

    double chiffreAffaires = (Double) request.getAttribute("chiffreAffaires");
    double paiementsEnAttente = (Double) request.getAttribute("paiementsEnAttente");
    double primesAnnuellesActives = (Double) request.getAttribute("primesAnnuellesActives");
    double totalIndemnisations = (Double) request.getAttribute("totalIndemnisations");
    double tauxSinistralite = (Double) request.getAttribute("tauxSinistralite");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Statistiques &amp; KPIs - Portail Assurance</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
</head>
<body>

    <%
		    Utilisateur navU = (Utilisateur) session.getAttribute("currentUser");
		    String navFile = (navU != null && navU.getRole() == Role.ADMIN)
		            ? "/WEB-INF/views/includes/navbar-admin.jsp"
		            : "/WEB-INF/views/includes/navbar-agent.jsp";
		%>
		<jsp:include page="<%= navFile %>"><jsp:param name="activePage" value="statistiques"/></jsp:include>

    <div class="container wide">
        <div class="card">
            <div class="header-row">
                <div>
                    <h1 class="page-title">Tableau de bord décisionnel &amp; Statistiques</h1>
                    <p class="page-subtitle">Indicateurs clés d'activité, portefeuille contrats, sinistralité et chiffre d'affaires</p>
                </div>
                <a href="<%= ctx %>/dashboard" class="btn-action btn-action-secondary">Retour au menu</a>
            </div>

            <!-- KPIs GLOBAUX -->
            <div class="kpi-grid">
                <div class="kpi-box">
                    <div class="info-label">Clients enregistrés</div>
                    <div class="kpi-number"><%= totalClients %></div>
                    <div class="kpi-sub"><%= totalAgents %> agent(s) instructeur(s)</div>
                </div>

                <div class="kpi-box">
                    <div class="info-label">Portefeuille contrats</div>
                    <div class="kpi-number"><%= totalContrats %></div>
                    <div class="kpi-sub"><%= contratsParStatut.getOrDefault("ACTIF", 0L) %> contrat(s) actif(s)</div>
                </div>

                <div class="kpi-box">
                    <div class="info-label">Chiffre d'affaires encaissé</div>
                    <div class="kpi-number kpi-positive"><%= String.format("%.2f €", chiffreAffaires) %></div>
                    <div class="kpi-sub">En attente : <%= String.format("%.2f €", paiementsEnAttente) %></div>
                </div>

                <div class="kpi-box">
                    <div class="info-label">Primes annuelles actives</div>
                    <div class="kpi-number"><%= String.format("%.2f €", primesAnnuellesActives) %></div>
                    <div class="kpi-sub">Revenu annuel récurrent</div>
                </div>

                <div class="kpi-box">
                    <div class="info-label">Sinistres déclarés</div>
                    <div class="kpi-number"><%= totalSinistres %></div>
                    <div class="kpi-sub"><%= sinistresParStatut.getOrDefault("INDEMNISE", 0L) %> indemnisé(s)</div>
                </div>

                <div class="kpi-box">
                    <div class="info-label">Indemnisations versées</div>
                    <div class="kpi-number kpi-negative"><%= String.format("%.2f €", totalIndemnisations) %></div>
                    <div class="kpi-sub">Ratio sinistres / primes : <%= String.format("%.1f %%", tauxSinistralite) %></div>
                </div>
            </div>
        </div>

        <!-- RÉPARTITION PAR TYPE D'ASSURANCE -->
        <div class="card">
            <h2>Répartition par formule d'assurance</h2>
            <% if (contratsParType == null || contratsParType.isEmpty()) { %>
                <div class="empty-state">Aucun contrat souscrit pour le moment.</div>
            <% } else { %>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Formule d'assurance</th>
                                <th>Nombre de contrats</th>
                                <th>Part du portefeuille</th>
                                <th>Cumul des primes</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map.Entry<String, Long> entry : contratsParType.entrySet()) {
                                String nom = entry.getKey();
                                long count = entry.getValue();
                                double pct = (totalContrats > 0) ? (count * 100.0 / totalContrats) : 0.0;
                                double primes = primesParType.getOrDefault(nom, 0.0);
                            %>
                                <tr>
                                    <td><strong><%= html(nom) %></strong></td>
                                    <td><%= count %></td>
                                    <td class="stats-bar-col">
                                        <span><%= String.format("%.1f %%", pct) %></span>
                                        <div class="bar-track">
                                            <div class="bar-fill" style="width: <%= Math.round(pct) %>%;"></div>
                                        </div>
                                    </td>
                                    <td><strong><%= String.format("%.2f €", primes) %></strong></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } %>
        </div>

        <!-- DÉTAIL PAR STATUT (CONTRATS & SINISTRES) -->
        <div class="two-cols">
            <div class="card">
                <h2>Contrats par statut</h2>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Statut</th>
                                <th>Volume</th>
                                <th>Part</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map.Entry<String, Long> entry : contratsParStatut.entrySet()) {
                                long count = entry.getValue();
                                double pct = (totalContrats > 0) ? (count * 100.0 / totalContrats) : 0.0;
                            %>
                                <tr>
                                    <td><span class="badge badge-<%= entry.getKey() %>"><%= entry.getKey() %></span></td>
                                    <td><strong><%= count %></strong></td>
                                    <td><%= String.format("%.1f %%", pct) %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="card">
                <h2>Sinistres par statut</h2>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <th>Statut</th>
                                <th>Volume</th>
                                <th>Part</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map.Entry<String, Long> entry : sinistresParStatut.entrySet()) {
                                long count = entry.getValue();
                                double pct = (totalSinistres > 0) ? (count * 100.0 / totalSinistres) : 0.0;
                            %>
                                <tr>
                                    <td><span class="badge badge-<%= entry.getKey() %>"><%= entry.getKey().replace('_', ' ') %></span></td>
                                    <td><strong><%= count %></strong></td>
                                    <td><%= String.format("%.1f %%", pct) %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- SINISTRES PAR TYPE -->
        <div class="card">
            <h2>Sinistres par type</h2>
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Type de sinistre</th>
                            <th>Nombre de sinistres</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map.Entry<String, Long> entry : sinistresParType.entrySet()) { %>
                            <tr>
                                <td><strong><%= entry.getKey().replace('_', ' ') %></strong></td>
                                <td><%= entry.getValue() %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

</body>
</html>