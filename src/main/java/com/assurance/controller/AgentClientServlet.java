package com.assurance.controller;

import java.io.IOException;
import java.util.List;

import com.assurance.dao.ClientDAO;
import com.assurance.dao.ContratDAO;
import com.assurance.dao.SinistreDAO;
import com.assurance.model.Client;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Consultation des clients par l'agent (section 2.1).
 *
 * GET /agent/clients          -> liste des clients (filtrable avec ?q=...)
 * GET /agent/clients?id=12    -> fiche du client : coordonnées, contrats, sinistres
 *
 * Protégée par AuthFilter (/agent/*) : accessible aux agents et aux admins.
 */
@WebServlet("/agent/clients")
public class AgentClientServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final ClientDAO clientDAO = new ClientDAO();
    private final ContratDAO contratDAO = new ContratDAO();
    private final SinistreDAO sinistreDAO = new SinistreDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.isBlank()) {
            afficherFiche(idParam, request, response);
            return;
        }

        String q = request.getParameter("q");
        List<Client> clients = clientDAO.rechercher(q);

        request.setAttribute("clients", clients);
        request.setAttribute("nbContratsParClient", contratDAO.compterParClient());
        request.setAttribute("q", (q != null) ? q.trim() : "");
        request.getRequestDispatcher("/WEB-INF/views/agent/clients.jsp").forward(request, response);
    }

    private void afficherFiche(String idParam, HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Long id;
        try {
            id = Long.parseLong(idParam.trim());
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Identifiant client invalide.");
            return;
        }

        Client client = clientDAO.findById(id);
        if (client == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Client introuvable.");
            return;
        }

        request.setAttribute("client", client);
        request.setAttribute("contrats", contratDAO.findByClientId(id));
        request.setAttribute("sinistres", sinistreDAO.findByClientIdAvecDetails(id));
        request.getRequestDispatcher("/WEB-INF/views/agent/client-fiche.jsp").forward(request, response);
    }
}
