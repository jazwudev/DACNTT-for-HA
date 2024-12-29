const { admin, database } = require('../../services/firebaseService');
const { v4: uuidv4 } = require('uuid');

class CourseController {
    static async createCourse(req, res) {
        const { title, description, level, duration, price, lessons } = req.body;

        try {
            const newCourseRef = database.ref('/courses').push();
            await newCourseRef.set({
                title,
                description,
                level,
                duration,
                price,
                lessons,
                createdAt: admin.database.ServerValue.TIMESTAMP,
                updatedAt: admin.database.ServerValue.TIMESTAMP,
            });

            res.status(201).json({ message: 'Course created successfully', courseId: newCourseRef.key });
        } catch (error) {
            console.error('Error creating course:', error);
            res.status(500).json({ message: 'Error creating course', error: error.message });
        }
    }

    static async getAllCourses(req, res) {
        try {
            const coursesRef = database.ref('/courses');
            const snapshot = await coursesRef.once('value');
            const courses = snapshot.val();

            if (!courses) {
                return res.status(404).json({ message: 'No courses found' });
            }

            const coursesList = Object.keys(courses).map(key => ({
                id: key,
                ...courses[key]
            }));

            res.status(200).json(coursesList);
        } catch (error) {
            console.error('Error fetching courses:', error);
            res.status(500).json({ message: 'Error fetching courses', error: error.message });
        }
    }

    static async getCourseById(req, res) {
        const { courseId } = req.params;

        try {
            const courseRef = database.ref(`/courses/${courseId}`);
            const snapshot = await courseRef.once('value');
            const course = snapshot.val();

            if (!course) {
                return res.status(404).json({ message: 'Course not found' });
            }

            res.status(200).json({ id: courseId, ...course });
        } catch (error) {
            console.error('Error fetching course:', error);
            res.status(500).json({ message: 'Error fetching course', error: error.message });
        }
    }

    static async updateCourse(req, res) {
        const { courseId } = req.params;
        const { title, description, level, duration, price, lessons } = req.body;

        try {
            const courseRef = database.ref(`/courses/${courseId}`);

            const snapshot = await courseRef.once('value');
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'Course not found' });
            }

            await courseRef.update({
                title,
                description,
                level,
                duration,
                price,
                lessons,
                updatedAt: admin.database.ServerValue.TIMESTAMP
            });

            res.status(200).json({ message: 'Course updated successfully' });
        } catch (error) {
            console.error('Error updating course:', error);
            res.status(500).json({ message: 'Error updating course', error: error.message });
        }
    }

    static async deleteCourse(req, res) {
        const { courseId } = req.params;

        try {
            const courseRef = database.ref(`/courses/${courseId}`);

            const snapshot = await courseRef.once('value');
            if (!snapshot.exists()) {
                return res.status(404).json({ message: 'Course not found' });
            }

            await courseRef.remove();

            res.status(200).json({ message: 'Course deleted successfully' });
        } catch (error) {
            console.error('Error deleting course:', error);
            res.status(500).json({ message: 'Error deleting course', error: error.message });
        }
    }

    static async searchCourses(req, res) {
        const { query } = req.query;

        try {
            const coursesRef = database.ref('/courses');
            const snapshot = await coursesRef.once('value');
            const courses = snapshot.val();

            if (!courses) {
                return res.status(404).json({ message: 'No courses found' });
            }

            const filteredCourses = Object.keys(courses)
                .filter(key => 
                    courses[key].title.toLowerCase().includes(query.toLowerCase())
                )
                .map(key => ({
                    id: key,
                    ...courses[key]
                }));

            res.status(200).json(filteredCourses);
        } catch (error) {
            console.error('Error searching courses:', error);
            res.status(500).json({ message: 'Error searching courses', error: error.message });
        }
    }
}

module.exports = CourseController;
