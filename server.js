import "dotenv/config";
import express from "express";
import { PrismaClient } from "@prisma/client";

const app = express();
const prisma = new PrismaClient();
const port = process.env.PORT || 3000;

app.use(express.json());

app.get("/health", (req, res) => {
  res.json({ status: "ok", app: "TaskVault" });
});

app.get("/api/tasks", async (req, res) => {
  try {
    const tasks = await prisma.task.findMany({
      orderBy: { createdAt: "desc" },
    });
    return res.json({ tasks });
  } catch (error) {
    console.error("Database error:", error.message);
    return res.status(500).json({ message: "Could not load tasks" });
  }
});

app.post("/api/tasks", async (req, res) => {
  const { title } = req.body;

  if (!title) {
    return res.status(400).json({ message: "title is required" });
  }

  try {
    const task = await prisma.task.create({ data: { title } });
    return res.status(201).json({ task });
  } catch (error) {
    console.error("Database error:", error.message);
    return res.status(500).json({ message: "Could not create task" });
  }
});

app.listen(port, () => {
  console.log(`TaskVault API running on http://localhost:${port}`);
});
