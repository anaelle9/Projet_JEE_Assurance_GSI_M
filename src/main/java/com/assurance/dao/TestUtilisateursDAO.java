package com.assurance.dao;

import com.assurance.dao.AdminDAO;
import com.assurance.dao.AgentDAO;
import com.assurance.dao.UtilisateurDAO;
import com.assurance.model.Administrateur;
import com.assurance.model.Agent;
import com.assurance.model.Role;
import com.assurance.model.Utilisateur;

public class TestUtilisateursDAO {

    public static void main(String[] args) {
        UtilisateurDAO utilisateurDAO = new UtilisateurDAO();
        AgentDAO agentDAO = new AgentDAO();
        AdminDAO adminDAO = new AdminDAO();

        System.out.println("=== TEST 1 : Création et insertion Admin & Agent ===");
        Administrateur admin = new Administrateur();
        admin.setNom("Dupont");
        admin.setPrenom("Jean");
        admin.setEmail("admin.test@assurance.fr");
        admin.setMotDePasse("Admin123!");
        admin.setRole(Role.ADMIN);
        adminDAO.save(admin);

        Agent agent = new Agent();
        agent.setNom("Durand");
        agent.setPrenom("Sophie");
        agent.setEmail("agent.test@assurance.fr");
        agent.setMotDePasse("Agent123!");
        agent.setRole(Role.AGENT);
        agent.setMatricule("AG-999");
        agentDAO.save(agent);

        System.out.println("=== TEST 2 : Recherche par Email (findByEmail) ===");
        Utilisateur trouve = utilisateurDAO.findByEmail("admin.test@assurance.fr");
        if (trouve != null) {
            System.out.println("Succès : Utilisateur trouvé -> " + trouve.getNom() + " (" + trouve.getRole() + ")");
        } else {
            System.err.println("Échec de findByEmail");
        }

        System.out.println("=== TEST 3 : Authentification ===");
        Utilisateur authOk = utilisateurDAO.authentifier("agent.test@assurance.fr", "Agent123!");
        System.out.println("Auth valide : " + (authOk != null ? "SUCCÈS" : "ÉCHEC"));

        Utilisateur authKo = utilisateurDAO.authentifier("agent.test@assurance.fr", "MauvaisMdp");
        System.out.println("Auth invalide rejetée : " + (authKo == null ? "SUCCÈS" : "ÉCHEC"));
    }
}