const express = require("express");
const router = express.Router();

const {
  createEvent,
  getEvents,
  getEventById,
  updateEvent,
  deleteEvent
} = require("../controllers/eventController");

// Ajouter un événement
router.post("/", createEvent);

// Afficher tous les événements
router.get("/", getEvents);

// Afficher un événement par ID
router.get("/:id", getEventById);

// Modifier un événement
router.put("/:id", updateEvent);

// Supprimer un événement
router.delete("/:id", deleteEvent);

module.exports = router;