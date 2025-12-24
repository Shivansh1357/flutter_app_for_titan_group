<?php

declare(strict_types=1);

final class ItemsRepository
{
    /**
     * @return array<int, array{id:int,title:string,subtitle:string,created_at:string}>
     */
    public function list(): array
    {
        return [
            [
                'id' => 1,
                'title' => 'Order #1042 - Grocery Delivery',
                'subtitle' => 'Milk, eggs, fresh bread, and seasonal fruit',
                'created_at' => '2025-12-20T09:10:00Z',
            ],
            [
                'id' => 2,
                'title' => 'Appointment - Dentist Checkup',
                'subtitle' => 'Downtown Clinic, 11:30 AM',
                'created_at' => '2025-12-20T14:30:00Z',
            ],
            [
                'id' => 3,
                'title' => 'Reminder - Pay Electricity Bill',
                'subtitle' => 'Due in 3 days (Autopay is off)',
                'created_at' => '2025-12-21T08:00:00Z',
            ],
            [
                'id' => 4,
                'title' => 'Trip - Weekend Getaway',
                'subtitle' => 'Book hotel and plan itinerary',
                'created_at' => '2025-12-21T12:15:00Z',
            ],
            [
                'id' => 5,
                'title' => 'Task - Renew Passport',
                'subtitle' => 'Upload documents and schedule appointment',
                'created_at' => '2025-12-21T17:40:00Z',
            ],
            [
                'id' => 6,
                'title' => 'Shopping List - Home Essentials',
                'subtitle' => 'Detergent, paper towels, trash bags',
                'created_at' => '2025-12-22T07:25:00Z',
            ],
            [
                'id' => 7,
                'title' => 'Meeting - Product Review',
                'subtitle' => 'Discuss sprint outcomes and next milestones',
                'created_at' => '2025-12-22T10:00:00Z',
            ],
            [
                'id' => 8,
                'title' => 'Workout - Strength Training',
                'subtitle' => 'Upper body focus (45 minutes)',
                'created_at' => '2025-12-22T18:10:00Z',
            ],
            [
                'id' => 9,
                'title' => 'Meal Prep - Chicken Bowl',
                'subtitle' => 'Rice, veggies, and yogurt dressing',
                'created_at' => '2025-12-23T06:50:00Z',
            ],
            [
                'id' => 10,
                'title' => 'Reading - “Atomic Habits”',
                'subtitle' => 'Finish Chapter 4 and take notes',
                'created_at' => '2025-12-23T13:20:00Z',
            ],
            [
                'id' => 11,
                'title' => 'Finance - Monthly Budget Review',
                'subtitle' => 'Check subscriptions and spending categories',
                'created_at' => '2025-12-23T19:05:00Z',
            ],
            [
                'id' => 12,
                'title' => 'Call - Family Catch-up',
                'subtitle' => 'Schedule a 20-minute call',
                'created_at' => '2025-12-24T08:30:00Z',
            ],
            [
                'id' => 13,
                'title' => 'Errand - Car Service',
                'subtitle' => 'Oil change + tire pressure check',
                'created_at' => '2025-12-24T10:10:00Z',
            ],
            [
                'id' => 14,
                'title' => 'Learning - Flutter Practice',
                'subtitle' => 'Build a small ListView screen with states',
                'created_at' => '2025-12-24T12:00:00Z',
            ],
            [
                'id' => 15,
                'title' => 'Plan - New Year Goals',
                'subtitle' => 'Health, career, and personal milestones',
                'created_at' => '2025-12-24T15:45:00Z',
            ],
            [
                'id' => 16,
                'title' => 'Playlist - Focus Music',
                'subtitle' => 'Create a 30-minute deep work playlist',
                'created_at' => '2025-12-24T16:20:00Z',
            ],
        ];
    }

    /**
     * @return array{id:int,title:string,subtitle:string,created_at:string}|null
     */
    public function getById(int $id): ?array
    {
        foreach ($this->list() as $item) {
            if (($item['id'] ?? null) === $id) {
                return $item;
            }
        }

        return null;
    }
}



