package com.assurance.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.assurance.model.Role;
import com.assurance.model.Utilisateur;
import com.assurance.service.AiService;

@WebServlet("/client/assistant")
public class AssistantServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final AiService aiService = new AiService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Utilisateur currentUser = (session != null) ? (Utilisateur) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (currentUser.getRole() != Role.CLIENT) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Réinitialiser la conversation si demandé
        if ("1".equals(request.getParameter("reset"))) {
            session.removeAttribute("historiqueChat");
            response.sendRedirect(request.getContextPath() + "/client/assistant");
            return;
        }

        request.getRequestDispatcher("/WEB-INF/views/client/assistant.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        Utilisateur currentUser = (session != null) ? (Utilisateur) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        if (currentUser.getRole() != Role.CLIENT) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String question = request.getParameter("question");
        if (question != null && !question.trim().isEmpty()) {
            @SuppressWarnings("unchecked")
            List<String[]> historique = (List<String[]>) session.getAttribute("historiqueChat");
            if (historique == null) {
                historique = new ArrayList<>();
            }

            String reponse = aiService.poserQuestion(currentUser, question.trim());
            String safeQuestion = question.trim().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
            String safeReponse = reponse.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
            historique.add(new String[]{safeQuestion, safeReponse});
            session.setAttribute("historiqueChat", historique);
        }

        response.sendRedirect(request.getContextPath() + "/client/assistant");
    }
}