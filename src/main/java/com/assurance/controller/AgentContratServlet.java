package com.assurance.controller;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.assurance.dao.ContratDAO;
import com.assurance.dao.GarantieDAO;
import com.assurance.model.Contrat;
import com.assurance.model.Garantie;
import com.assurance.model.Role;
import com.assurance.model.Utilisateur;

@WebServlet("/agent/contrats")
public class AgentContratServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final ContratDAO contratDAO = new ContratDAO();
    private final GarantieDAO garantieDAO = new GarantieDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Utilisateur u = (session != null) ? (Utilisateur) session.getAttribute("currentUser") : null;
        if (u == null || (u.getRole() != Role.AGENT && u.getRole() != Role.ADMIN)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String q = request.getParameter("q");
        List<Contrat> contrats = contratDAO.rechercher(q);
        List<Garantie> toutesGaranties = garantieDAO.findAll();

        request.setAttribute("contrats", contrats);
        request.setAttribute("toutesGaranties", toutesGaranties);
        request.setAttribute("q", (q != null) ? q : "");
        request.getRequestDispatcher("/WEB-INF/views/agent/gestion-contrats.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        Utilisateur u = (session != null) ? (Utilisateur) session.getAttribute("currentUser") : null;
        if (u == null || (u.getRole() != Role.AGENT && u.getRole() != Role.ADMIN)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        String contratIdParam = request.getParameter("contratId");

        if (contratIdParam != null && action != null) {
            try {
                Long contratId = Long.parseLong(contratIdParam);
                Contrat contrat = contratDAO.findByIdWithDetails(contratId);

                if (contrat != null) {
                    switch (action) {
                        case "activer":
                            contrat.activer();
                            break;
                        case "suspendre":
                            contrat.suspendre();
                            break;
                        case "resilier":
                            contrat.resilier();
                            break;
                        case "renouveler":
                            LocalDate base = (contrat.getDateFin() != null && contrat.getDateFin().isAfter(LocalDate.now()))
                                    ? contrat.getDateFin()
                                    : LocalDate.now();
                            contrat.renouveler(base.plusYears(1));
                            break;
                        case "ajouterGarantie":
                            String gIdParam = request.getParameter("garantieId");
                            if (gIdParam != null && !gIdParam.isEmpty()) {
                                Garantie g = garantieDAO.findById(Long.parseLong(gIdParam));
                                if (g != null && contrat.getGaranties().stream().noneMatch(x -> x.getId().equals(g.getId()))) {
                                    contrat.getGaranties().add(g);
                                }
                            }
                            break;
                        case "retirerGarantie":
                            String gRemoveParam = request.getParameter("garantieId");
                            if (gRemoveParam != null && !gRemoveParam.isEmpty()) {
                                Long gId = Long.parseLong(gRemoveParam);
                                contrat.getGaranties().removeIf(x -> x.getId().equals(gId));
                            }
                            break;
                        default:
                            break;
                    }
                    contratDAO.update(contrat);
                    response.sendRedirect(request.getContextPath() + "/agent/contrats?msg=ok");
                    return;
                }
            } catch (NumberFormatException ignored) {
            }
        }
        response.sendRedirect(request.getContextPath() + "/agent/contrats");
    }
}