package com.assurance.controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.assurance.dao.ClientDAO;
import com.assurance.dao.UtilisateurDAO;
import com.assurance.model.Client;
import com.assurance.model.Utilisateur;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UtilisateurDAO utilisateurDAO;
    private ClientDAO clientDAO;

    @Override
    public void init() {
        this.utilisateurDAO = new UtilisateurDAO();
        this.clientDAO = new ClientDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Utilisateur u = (Utilisateur) session.getAttribute("currentUser");
        String nom = request.getParameter("nom");
        String prenom = request.getParameter("prenom");
        String email = request.getParameter("email");
        String motDePasse = request.getParameter("motDePasse");

        if (estVide(nom) || estVide(prenom) || estVide(email)) {
            request.setAttribute("errorMessage", "Le nom, le prénom et l'email sont obligatoires.");
            request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
            return;
        }

        String nouvelEmail = email.trim();
        if (!nouvelEmail.equalsIgnoreCase(u.getEmail()) && utilisateurDAO.findByEmail(nouvelEmail) != null) {
            request.setAttribute("errorMessage", "Cette adresse email est déjà utilisée par un autre compte.");
            request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
            return;
        }

        if (u instanceof Client) {
            String telephone = request.getParameter("telephone");
            String adresse = request.getParameter("adresse");
            String numeroSecu = request.getParameter("numeroSecuriteSociale");

            if (estVide(telephone) || estVide(adresse) || estVide(numeroSecu)) {
                request.setAttribute("errorMessage", "Le téléphone, l'adresse et le numéro de sécurité sociale sont obligatoires.");
                request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
                return;
            }

            String telClean = telephone.trim();
            if (!telClean.matches("^0[0-9]{9}$")) {
                request.setAttribute("errorMessage", "Le numéro de téléphone doit contenir exactement 10 chiffres et commencer par 0.");
                request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
                return;
            }

            String secuClean = numeroSecu.trim();
            if (!secuClean.matches("^[0-9]{13,15}$")) {
                request.setAttribute("errorMessage", "Le numéro de sécurité sociale doit contenir uniquement 13 à 15 chiffres.");
                request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
                return;
            }

            u.setNom(nom.trim());
            u.setPrenom(prenom.trim());
            u.setEmail(nouvelEmail);
            if (motDePasse != null && !motDePasse.trim().isEmpty()) {
                u.setMotDePasse(motDePasse);
            }

            Client c = (Client) u;
            c.setTelephone(telClean);
            c.setAdresse(adresse.trim());
            c.setNumeroSecuriteSociale(secuClean);
            u = clientDAO.update(c);
        } else {
            u.setNom(nom.trim());
            u.setPrenom(prenom.trim());
            u.setEmail(nouvelEmail);
            if (motDePasse != null && !motDePasse.trim().isEmpty()) {
                u.setMotDePasse(motDePasse);
            }
            u = utilisateurDAO.update(u);
        }

        session.setAttribute("currentUser", u);
        request.setAttribute("successMessage", "Vos informations personnelles ont bien été mises à jour.");
        request.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(request, response);
    }

    private boolean estVide(String val) {
        return val == null || val.trim().isEmpty();
    }
}