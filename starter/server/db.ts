import { readFileSync, existsSync } from 'node:fs'
import { resolve, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import pg from 'pg'

// Корень проекта: server/index.ts -> .., deploy/server.mjs (сборка) -> ..
export const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..')

export interface AppConfig {
  port: number
  db: { host: string; port: number; database: string; user: string; password: string }
  devUser?: string
}

const configPath = process.env.PULSE_CONFIG ?? resolve(ROOT, 'config.json')
if (!existsSync(configPath)) {
  throw new Error(`Нет файла конфигурации ${configPath}. Скопируйте config.example.json в config.json и укажите пароль БД.`)
}

export const config: AppConfig = JSON.parse(readFileSync(configPath, 'utf8'))

export const pool = new pg.Pool({ ...config.db, max: 4 })
