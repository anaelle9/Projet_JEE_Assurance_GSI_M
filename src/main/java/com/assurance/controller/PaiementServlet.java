package com.assurance.controller;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.assurance.dao.ContratDAO;
import com.assurance.dao.PaiementDAO;
import com.assurance.model.Contrat;
import com.assurance.model.Paiement;
import com.assurance.model.Utilisateur;

/**
 * Suivi des paiements du client connecté, contrat par contrat.
 * Protégée par AuthFilter (/client/*) : seul un client y accède.
 */
@WebServlet("/client/paiements")
public class PaiementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final ContratDAO contratDAO = new ContratDAO();
    private final PaiementDAO paiementDAO = new PaiementDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Utilisateur client = (Utilisateur) session.getAttribute("currentUser");

        // Les contrats du client connecté
        List<Contrat> contrats = contratDAO.findByClientId(client.getId());

        // Pour chaque contrat, la liste de ses paiements (clé = id du contrat)
        Map<Long, List<Paiement>> paiementsParContrat = new HashMap<>();
        for (Contrat c : contrats) {
            paiementsParContrat.put(c.getId(), paiementDAO.findByContratId(c.getId()));
        }

        request.setAttribute("contrats", contrats);
        request.setAttribute("paiementsParContrat", paiementsParContrat);
        request.getRequestDispatcher("/WEB-INF/views/client/paiements.jsp")
               .forward(request, response);
    }
}
