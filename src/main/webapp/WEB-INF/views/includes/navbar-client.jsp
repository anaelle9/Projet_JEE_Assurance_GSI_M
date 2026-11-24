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
        <a href="<%= navCtx %>/client/contrats" class="nav-link <%= "contrats".equals(activePage) ? "active" : "" %>">Mes contrats</a>
        <a href="<%= navCtx %>/client/sinistres" class="nav-link <%= "sinistres".equals(activePage) ? "active" : "" %>">Mes sinistres</a>
        <a href="<%= navCtx %>/client/paiements" class="nav-link <%= "paiements".equals(activePage) ? "active" : "" %>">Mes paiements</a>
        <a href="<%= navCtx %>/client/assistant" class="nav-link <%= "assistant".equals(activePage) ? "active" : "" %>">Assistant IA</a>
        <a href="<%= navCtx %>/logout" class="btn-logout">Se déconnecter</a>
    </div>
</nav>