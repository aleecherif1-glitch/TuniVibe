const Event = require("../models/Event");

// Ajouter un événement
exports.createEvent = async (req, res) => {
  try {
    const event = await Event.create(req.body);

    res.status(201).json({
      message: "Événement ajouté avec succès",
      event
    });
  } catch (error) {
    res.status(400).json({
      message: error.message
    });
  }
};

// Afficher tous les événements
exports.getEvents = async (req, res) => {
  try {
    const events = await Event.find();

    res.status(200).json(events);
  } catch (error) {
    res.status(500).json({
      message: error.message
    });
  }
};

// Afficher un événement
exports.getEventById = async (req, res) => {
  try {
    const event = await Event.findById(req.params.id);

    if (!event) {
      return res.status(404).json({
        message: "Événement introuvable"
      });
    }

    res.status(200).json(event);
  } catch (error) {
    res.status(400).json({
      message: error.message
    });
  }
};

// Modifier un événement
exports.updateEvent = async (req, res) => {
  try {
    const event = await Event.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );

    if (!event) {
      return res.status(404).json({
        message: "Événement introuvable"
      });
    }

    res.status(200).json({
      message: "Événement modifié avec succès",
      event
    });
  } catch (error) {
    res.status(400).json({
      message: error.message
    });
  }
};

// Supprimer un événement
exports.deleteEvent = async (req, res) => {
  try {
    const event = await Event.findByIdAndDelete(req.params.id);

    if (!event) {
      return res.status(404).json({
        message: "Événement introuvable"
      });
    }

    res.status(200).json({
      message: "Événement supprimé avec succès"
    });
  } catch (error) {
    res.status(400).json({
      message: error.message
    });
  }
};