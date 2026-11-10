package com.assurance.util;

import java.time.LocalDate;

import com.assurance.dao.AdminDAO;
import com.assurance.dao.AgentDAO;
import com.assurance.dao.ClientDAO;
import com.assurance.dao.ContratDAO;
import com.assurance.dao.SinistreDAO;
import com.assurance.dao.TypeAssuranceDAO;
import com.assurance.dao.UtilisateurDAO;
import com.assurance.model.Administrateur;
import com.assurance.model.Agent;
import com.assurance.model.Client;
import com.assurance.model.Contrat;
import com.assurance.model.Sinistre;
import com.assurance.model.StatutContrat;
import com.assurance.model.TypeAssurance;
import com.assurance.model.TypeSinistre;

/**
 * Remplit la base avec des données de test, via les DAO.
 * Lancer cette classe (main) une seule fois. Si les données existent déjà, elle ne fait rien.
 *
 * Contenu : 1 admin, 2 agents, 3 clients, 2 types d'assurance, 3 contrats, 2 sinistres.
 */
public class DataInitializer {

    public static void main(String[] args) {
        initialiser();
        HibernateUtil.shutdown();
    }

    public static void initialiser() {
        UtilisateurDAO utilisateurDAO = new UtilisateurDAO();
        if (utilisateurDAO.findByEmail("admin@assurance.fr") != null) {
            System.out.println("Les données de test existent déjà : rien à faire.");
            return;
        }

        AdminDAO adminDAO = new AdminDAO();
        AgentDAO agentDAO = new AgentDAO();
        ClientDAO clientDAO = new ClientDAO();
        TypeAssuranceDAO typeDAO = new TypeAssuranceDAO();
        ContratDAO contratDAO = new ContratDAO();
        SinistreDAO sinistreDAO = new SinistreDAO();

        // 1. Un administrateur
        adminDAO.save(new Administrateur("Admin", "Test", "admin@assurance.fr", "admin"));

        // 2. Deux agents
        agentDAO.save(new Agent("Dupont", "Jean", "agent1@assurance.fr", "agent1", "AG001"));
        agentDAO.save(new Agent("Leroy", "Sophie", "agent2@assurance.fr", "agent2", "AG002"));

        // 3. Trois clients
        Client client1 = clientDAO.save(new Client("Durand", "Paul", "client1@assurance.fr", "client1",
                "0601020301", "1 rue de Paris, 75001 Paris", "1800175000001"));
        Client client2 = clientDAO.save(new Client("Martin", "Claire", "client2@assurance.fr", "client2",
                "0601020302", "12 avenue Victor Hugo, 69002 Lyon", "2850269000002"));
        Client client3 = clientDAO.save(new Client("Petit", "Luc", "client3@assurance.fr", "client3",
                "0601020303", "5 place du Marché, 13001 Marseille", "1900113000003"));

        // 4. Deux types d'assurance
        TypeAssurance auto = typeDAO.save(new TypeAssurance("Auto", "Assurance automobile", 450.0));
        TypeAssurance habitation = typeDAO.save(new TypeAssurance("Habitation", "Assurance habitation", 300.0));

        // 5. Trois contrats actifs
        Contrat contrat1 = new Contrat("CT-2026-001", LocalDate.of(2026, 1, 1), LocalDate.of(2027, 12, 31),
                450.0, client1, auto);
        contrat1.setStatut(StatutContrat.ACTIF);
        contrat1 = contratDAO.save(contrat1);

        Contrat contrat2 = new Contrat("CT-2026-002", LocalDate.of(2026, 1, 1), LocalDate.of(2027, 12, 31),
                300.0, client2, habitation);
        contrat2.setStatut(StatutContrat.ACTIF);
        contrat2 = contratDAO.save(contrat2);

        Contrat contrat3 = new Contrat("CT-2026-003", LocalDate.of(2026, 3, 1), LocalDate.of(2027, 2, 28),
                450.0, client3, auto);
        contrat3.setStatut(StatutContrat.ACTIF);
        contratDAO.save(contrat3);

        // 6. Deux sinistres
        sinistreDAO.save(new Sinistre("SIN-2026-001", LocalDate.of(2026, 6, 15), TypeSinistre.ACCIDENT,
                "Accrochage sur un parking", 1200.0, contrat1));
        sinistreDAO.save(new Sinistre("SIN-2026-002", LocalDate.of(2026, 8, 3), TypeSinistre.DEGAT_DES_EAUX,
                "Fuite dans la salle de bain", 800.0, contrat2));

        System.out.println("Données de test créées : 1 admin, 2 agents, 3 clients, 2 types, 3 contrats, 2 sinistres.");
    }
}
