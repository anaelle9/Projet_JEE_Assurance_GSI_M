<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String navCtx = request.getContextPath();
    String activePage = request.getParameter("activePage");
    if (activePage == null) activePage = "";
%>
<nav class="navbar">
    <a href="<%= navCtx %>/dashboard" class="navbar-brand">Portail Assurance</a>
    <div class="nav-links">
        <a href="<%= navCtx %>/dashboard" class="nav-link <%= "dashboard".equals(activePage) ? "active" : "" %>">Tableau de bord</a>
        <a href="<%= navCtx %>/admin/utilisateurs" class="nav-link <%= "utilisateurs".equals(activePage) ? "active" : "" %>">Utilisateurs</a>
        <a href="<%= navCtx %>/admin/assurances" class="nav-link <%= "assurances".equals(activePage) ? "active" : "" %>">Assurances</a>
        <a href="<%= navCtx %>/agent/clients" class="nav-link <%= "clients".equals(activePage) ? "active" : "" %>">Clients</a>
        <a href="<%= navCtx %>/agent/contrats" class="nav-link <%= "contrats".equals(activePage) ? "active" : "" %>">Contrats</a>
        <a href="<%= navCtx %>/agent/garanties" class="nav-link <%= "garanties".equals(activePage) ? "active" : "" %>">Garanties</a>
        <a href="<%= navCtx %>/agent/paiements" class="nav-link <%= "paiements".equals(activePage) ? "active" : "" %>">Paiements</a>
        <a href="<%= navCtx %>/agent/remboursements" class="nav-link <%= "remboursements".equals(activePage) ? "active" : "" %>">Remboursements</a>
        <a href="<%= navCtx %>/agent/sinistres" class="nav-link <%= "sinistres".equals(activePage) ? "active" : "" %>">Sinistres</a>
        <a href="<%= navCtx %>/agent/statistiques" class="nav-link <%= "statistiques".equals(activePage) ? "active" : "" %>">Statistiques</a>
        <a href="<%= navCtx %>/logout" class="btn-logout">Se déconnecter</a>
    </div>
</nav>