package com.assurance.util;

import java.time.LocalDate;

import com.assurance.dao.AdminDAO;
import com.assurance.dao.AgentDAO;
import com.assurance.dao.ClientDAO;
import com.assurance.dao.ContratDAO;
import com.assurance.dao.GarantieDAO;
import com.assurance.dao.PaiementDAO;
import com.assurance.dao.SinistreDAO;
import com.assurance.dao.TypeAssuranceDAO;
import com.assurance.dao.UtilisateurDAO;
import com.assurance.model.Administrateur;
import com.assurance.model.Agent;
import com.assurance.model.Client;
import com.assurance.model.Contrat;
import com.assurance.model.Garantie;
import com.assurance.model.ModePaiement;
import com.assurance.model.Paiement;
import com.assurance.model.Sinistre;
import com.assurance.model.StatutContrat;
import com.assurance.model.StatutPaiement;
import com.assurance.model.TypeAssurance;
import com.assurance.model.TypeSinistre;

public class DataInitializer {

    public static void main(String[] args) {
        initialiser();
        ajouterPaiements();
        HibernateUtil.shutdown();
    }

    public static void initialiser() {
        GarantieDAO garantieDAO = new GarantieDAO();
        TypeAssuranceDAO typeDAO = new TypeAssuranceDAO();

        // 1. Création ou récupération des 6 garanties séparées (idempotent)
        Garantie rc = getOrCreateGarantie(garantieDAO,
                "Responsabilité civile", "Couverture des dommages causés aux tiers", 1000000.0);
        Garantie vol = getOrCreateGarantie(garantieDAO,
                "Vol", "Indemnisation en cas de vol ou cambriolage", 25000.0);
        Garantie incendie = getOrCreateGarantie(garantieDAO,
                "Incendie", "Couverture des dommages liés au feu et aux explosions", 50000.0);
        Garantie accident = getOrCreateGarantie(garantieDAO,
                "Accident", "Prise en charge des dommages corporels et matériels suite à un accident", 100000.0);
        Garantie degatEaux = getOrCreateGarantie(garantieDAO,
                "Dégâts des eaux", "Prise en charge des fuites, ruptures de canalisations et infiltrations", 30000.0);
        Garantie assistance = getOrCreateGarantie(garantieDAO,
                "Assistance", "Dépannage, remorquage et rapatriement 24h/24", 1500.0);

        // 2. Création ou récupération des 5 types d'assurance (idempotent)
        TypeAssurance auto = getOrCreateType(typeDAO,
                "Auto", "Assurance automobile tous risques et tiers", 450.0,
                rc, vol, incendie, accident, assistance);
        TypeAssurance habitation = getOrCreateType(typeDAO,
                "Habitation", "Assurance multirisque habitation", 300.0,
                rc, degatEaux, vol, incendie);
        getOrCreateType(typeDAO,
                "Santé", "Complémentaire santé et frais médicaux", 600.0,
                accident, assistance);
        getOrCreateType(typeDAO,
                "Voyage", "Couverture internationale, annulation et rapatriement", 120.0,
                assistance, accident, vol);
        getOrCreateType(typeDAO,
                "Professionnelle", "Protection de l'activité et des locaux professionnels", 850.0,
                rc, incendie, vol, degatEaux);

        UtilisateurDAO utilisateurDAO = new UtilisateurDAO();
        if (utilisateurDAO.findByEmail("admin@assurance.fr") != null) {
            System.out.println("Les données de test existent déjà (5 types et 6 garanties vérifiés).");
            return;
        }

        AdminDAO adminDAO = new AdminDAO();
        AgentDAO agentDAO = new AgentDAO();
        ClientDAO clientDAO = new ClientDAO();
        ContratDAO contratDAO = new ContratDAO();
        SinistreDAO sinistreDAO = new SinistreDAO();

        // 3. Un administrateur
        adminDAO.save(new Administrateur("Admin", "Test", "admin@assurance.fr", "admin"));

        // 4. Deux agents
        agentDAO.save(new Agent("Dupont", "Jean", "agent1@assurance.fr", "agent1", "AG001"));
        agentDAO.save(new Agent("Leroy", "Sophie", "agent2@assurance.fr", "agent2", "AG002"));

        // 5. Trois clients
        Client client1 = clientDAO.save(new Client("Durand", "Paul", "client1@assurance.fr", "client1",
                "0601020301", "1 rue de Paris, 75001 Paris", "1800175000001"));
        Client client2 = clientDAO.save(new Client("Martin", "Claire", "client2@assurance.fr", "client2",
                "0601020302", "12 avenue Victor Hugo, 69002 Lyon", "2850269000002"));
        Client client3 = clientDAO.save(new Client("Petit", "Luc", "client3@assurance.fr", "client3",
                "0601020303", "5 place du Marché, 13001 Marseille", "1900113000003"));

        // 6. Trois contrats actifs
        Contrat contrat1 = new Contrat("CT-2026-001", LocalDate.of(2026, 1, 1), LocalDate.of(2027, 12, 31),
                450.0, client1, auto);
        contrat1.setStatut(StatutContrat.ACTIF);
        contrat1.getGaranties().addAll(auto.getGaranties());
        contrat1 = contratDAO.save(contrat1);

        Contrat contrat2 = new Contrat("CT-2026-002", LocalDate.of(2026, 1, 1), LocalDate.of(2027, 12, 31),
                300.0, client2, habitation);
        contrat2.setStatut(StatutContrat.ACTIF);
        contrat2.getGaranties().addAll(habitation.getGaranties());
        contrat2 = contratDAO.save(contrat2);

        Contrat contrat3 = new Contrat("CT-2026-003", LocalDate.of(2026, 3, 1), LocalDate.of(2027, 2, 28),
                450.0, client3, auto);
        contrat3.setStatut(StatutContrat.ACTIF);
        contrat3.getGaranties().addAll(auto.getGaranties());
        contratDAO.save(contrat3);

        // 7. Deux sinistres
        sinistreDAO.save(new Sinistre("SIN-2026-001", LocalDate.of(2026, 6, 15), TypeSinistre.ACCIDENT,
                "Accrochage sur un parking", 1200.0, contrat1));
        sinistreDAO.save(new Sinistre("SIN-2026-002", LocalDate.of(2026, 8, 3), TypeSinistre.DEGAT_DES_EAUX,
                "Fuite dans la salle de bain", 800.0, contrat2));

        System.out.println("Données créées : 1 admin, 2 agents, 3 clients, 5 types, 6 garanties, 3 contrats, 2 sinistres.");
    }

    private static Garantie getOrCreateGarantie(GarantieDAO dao, String nom, String description, double plafond) {
        for (Garantie g : dao.findAll()) {
            if (g.getNom() != null && g.getNom().equalsIgnoreCase(nom)) {
                return g;
            }
        }
        return dao.save(new Garantie(nom, description, plafond));
    }

    private static TypeAssurance getOrCreateType(TypeAssuranceDAO dao, String nom, String description,
		            double prixBase, Garantie... garanties) {
		org.hibernate.Transaction tx = null;
		try (org.hibernate.Session session = HibernateUtil.getSessionFactory().openSession()) {
			tx = session.beginTransaction();
			TypeAssurance existant = session.createQuery(
					"FROM TypeAssurance t WHERE lower(t.nom) = :nom", TypeAssurance.class)
					.setParameter("nom", nom.toLowerCase())
					.uniqueResult();
		
			if (existant == null) {
				existant = new TypeAssurance(nom, description, prixBase);
				for (Garantie g : garanties) {
					existant.ajouterGarantie(session.merge(g));
				}
				session.persist(existant);
			} else {
					for (Garantie g : garanties) {
						Garantie managedG = session.merge(g);
						boolean dejaPresente = existant.getGaranties().stream()
								.anyMatch(eg -> eg.getId() != null && eg.getId().equals(managedG.getId()));
						if (!dejaPresente) {
							existant.ajouterGarantie(managedG);
						}
					}
					existant = session.merge(existant);
			}
			tx.commit();
			return existant;
		} catch (Exception e) {
			if (tx != null) tx.rollback();
			throw e;
		}
	}

    public static void ajouterPaiements() {
        PaiementDAO paiementDAO = new PaiementDAO();
        boolean existeValide = !paiementDAO.findByStatut(StatutPaiement.VALIDE).isEmpty();
        boolean existeAttente = !paiementDAO.findByStatut(StatutPaiement.EN_ATTENTE).isEmpty();
        if (existeValide && existeAttente) {
            System.out.println("Les paiements de test existent déjà : rien à faire.");
            return;
        }

        ContratDAO contratDAO = new ContratDAO();
        Contrat contrat1 = null;
        Contrat contrat2 = null;
        for (Contrat c : contratDAO.findAll()) {
            if ("CT-2026-001".equals(c.getNumeroContrat())) {
                contrat1 = c;
            }
            if ("CT-2026-002".equals(c.getNumeroContrat())) {
                contrat2 = c;
            }
        }
        if (contrat1 == null || contrat2 == null) {
            System.out.println("Contrats de test introuvables : impossible d'ajouter les paiements.");
            return;
        }

        if (!existeValide) {
            Paiement valide = new Paiement("DEMO-VALIDE-01", 450.0, LocalDate.of(2026, 11, 1),
                    ModePaiement.VIREMENT, contrat1);
            valide.validerPaiement();
            paiementDAO.save(valide);
            System.out.println("Paiement VALIDE de démonstration ajouté.");
        }

        if (!existeAttente) {
            Paiement attente = new Paiement("DEMO-ATTENTE-01", 300.0, LocalDate.of(2026, 12, 1),
                    ModePaiement.PRELEVEMENT, contrat2);
            paiementDAO.save(attente);
            System.out.println("Paiement EN_ATTENTE de démonstration ajouté.");
        }
    }
}