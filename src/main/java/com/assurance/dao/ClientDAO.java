package com.assurance.dao;

import com.assurance.model.Client;
import org.hibernate.Session;
import java.util.List;
import java.util.Optional;

public class ClientDAO extends AbstractHibernateDAO<Client, Long> {

    public ClientDAO() {
        super(Client.class);
    }

    // Méthode spécifique utile pour vérifier les doublons ou la connexion
    public Optional<Client> findByEmail(String email) {
        try (Session session = getSession()) {
            return session.createQuery("from Client where email = :email", Client.class)
                    .setParameter("email", email)
                    .uniqueResultOptional();
        }
    }

    // Recherche par nom, prénom, email ou téléphone (liste complète si mot-clé vide)
    public List<Client> rechercher(String motCle) {
        try (Session session = getSession()) {
            if (motCle == null || motCle.trim().isEmpty()) {
                return session.createQuery(
                        "from Client c order by c.nom, c.prenom", Client.class)
                    .getResultList();
            }
            String pattern = "%" + motCle.trim().toLowerCase() + "%";
            return session.createQuery(
                    "from Client c "
                  + "where lower(c.nom) like :q or lower(c.prenom) like :q "
                  + "or lower(c.email) like :q or c.telephone like :q "
                  + "order by c.nom, c.prenom", Client.class)
                .setParameter("q", pattern)
                .getResultList();
        }
    }
}