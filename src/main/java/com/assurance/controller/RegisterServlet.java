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

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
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
        if (session != null && session.getAttribute("currentUser") != null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String nom = request.getParameter("nom");
        String prenom = request.getParameter("prenom");
        String email = request.getParameter("email");
        String telephone = request.getParameter("telephone");
        String adresse = request.getParameter("adresse");
        String numeroSecu = request.getParameter("numeroSecuriteSociale");
        String motDePasse = request.getParameter("motDePasse");

        if (estVide(nom) || estVide(prenom) || estVide(email) || estVide(telephone)
                || estVide(adresse) || estVide(numeroSecu) || estVide(motDePasse)) {
            request.setAttribute("errorMessage", "Veuillez remplir tous les champs.");
            garderSaisie(request, nom, prenom, email, telephone, adresse, numeroSecu);
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        String telClean = telephone.trim();
        if (!telClean.matches("^0[0-9]{9}$")) {
            request.setAttribute("errorMessage", "Le numéro de téléphone doit contenir exactement 10 chiffres et commencer par 0.");
            garderSaisie(request, nom, prenom, email, telephone, adresse, numeroSecu);
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        String secuClean = numeroSecu.trim();
        if (!secuClean.matches("^[0-9]{13,15}$")) {
            request.setAttribute("errorMessage", "Le numéro de sécurité sociale doit contenir uniquement 13 à 15 chiffres.");
            garderSaisie(request, nom, prenom, email, telephone, adresse, numeroSecu);
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        if (utilisateurDAO.findByEmail(email.trim()) != null) {
            request.setAttribute("errorMessage", "Cette adresse email est déjà utilisée.");
            garderSaisie(request, nom, prenom, email, telephone, adresse, numeroSecu);
            request.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(request, response);
            return;
        }

        Client nouveauClient = new Client(
                nom.trim(),
                prenom.trim(),
                email.trim(),
                motDePasse,
                telClean,
                adresse.trim(),
                secuClean
        );
        nouveauClient = clientDAO.save(nouveauClient);

        HttpSession session = request.getSession(true);
        session.setAttribute("currentUser", nouveauClient);
        session.setAttribute("userRole", nouveauClient.getRole().name());

        response.sendRedirect(request.getContextPath() + "/dashboard");
    }

    private boolean estVide(String val) {
        return val == null || val.trim().isEmpty();
    }

    private void garderSaisie(HttpServletRequest request, String nom, String prenom, String email,
                              String telephone, String adresse, String numeroSecu) {
        request.setAttribute("nom", nom);
        request.setAttribute("prenom", prenom);
        request.setAttribute("email", email);
        request.setAttribute("telephone", telephone);
        request.setAttribute("adresse", adresse);
        request.setAttribute("numeroSecuriteSociale", numeroSecu);
    }
}